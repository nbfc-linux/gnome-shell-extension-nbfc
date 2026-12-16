import Clutter from 'gi://Clutter';
import GObject from 'gi://GObject';
import St from 'gi://St';

import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {Button as PanelMenuButton} from 'resource:///org/gnome/shell/ui/panelMenu.js';
import {PopupBaseMenuItem, PopupMenuItem, Switch} from 'resource:///org/gnome/shell/ui/popupMenu.js';
import {Slider} from 'resource:///org/gnome/shell/ui/slider.js';

import * as Service from './service.js';

const FAN_BLADES = 3;

// Three-blade fan silhouette drawn in the theme foreground color, so it adapts
// to light/dark themes and hover like any other panel icon.
const FanIcon = GObject.registerClass(class FanIcon extends St.DrawingArea {
    vfunc_get_preferred_width(_forHeight) {
        return [20, 20];
    }

    vfunc_get_preferred_height(_forWidth) {
        return [20, 20];
    }

    vfunc_repaint() {
        const [w, h] = this.get_surface_size();
        if (w <= 0 || h <= 0)
            return;

        const cr = this.get_context();
        const color = this.get_theme_node().get_foreground_color();
        cr.setSourceRGBA(color.red, color.green, color.blue, color.alpha);

        const r = Math.min(w, h) / 2;
        const hub = r * 0.18;
        const root = hub * 0.8;
        const tip = r * 0.98;
        const wide = r * 0.38;

        for (let i = 0; i < FAN_BLADES; i++) {
            cr.save();
            cr.translate(w / 2, h / 2);
            cr.rotate(i * 2 * Math.PI / FAN_BLADES - Math.PI / 2);
            cr.moveTo(0, -root);
            cr.curveTo(wide, -root - tip * 0.12, wide * 0.85, -tip * 0.72, 0, -tip);
            cr.curveTo(-wide * 0.5, -tip * 0.72, -wide * 0.5, -root - tip * 0.12, 0, -root);
            cr.fill();
            cr.restore();
        }

        cr.arc(w / 2, h / 2, hub, 0, 2 * Math.PI);
        cr.fill();
        cr.$dispose();
    }
});

// One menu row per fan: name, speed slider and auto toggle. Slider and toggle
// stay in sync locally; every user change issues exactly one nbfc command.
const FanRow = GObject.registerClass(class FanRow extends PopupBaseMenuItem {
    _init(fan, index, hooks) {
        super._init({activate: false});
        this._index = index;
        this._hooks = hooks;
        this._updating = false;
        this._dragging = false;

        this._label = new St.Label({
            text: fan.Name ?? `Fan ${index}`,
            y_align: Clutter.ActorAlign.CENTER,
        });
        this.add_child(this._label);

        this._slider = new Slider(this._fraction(fan));
        this._slider.y_align = Clutter.ActorAlign.CENTER;
        this._slider.connect('drag-begin', () => {
            this._dragging = true;
        });
        this._slider.connect('drag-end', () => {
            this._dragging = false;
            this._speedChanged();
        });
        this._slider.connect('notify::value', () => {
            if (!this._dragging)
                this._speedChanged();
        });
        this.add_child(this._slider);

        this._switch = new Switch(Boolean(fan.AutoMode));
        this._switch.connect('notify::state', () => this._switchChanged());
        this.add_child(this._switch);
    }

    _fraction(fan) {
        const speed = fan.RequestedSpeed ?? 100;
        return Math.min(1, Math.max(0, speed / 100));
    }

    // Refresh slider and toggle from a fresh daemon status without emitting
    // commands back into the service.
    setValues(fan) {
        this._updating = true;
        this._switch.state = Boolean(fan.AutoMode);
        this._slider.value = this._fraction(fan);
        this._updating = false;
    }

    _speedChanged() {
        if (this._updating)
            return;
        this._updating = true;
        this._switch.state = false;
        this._updating = false;
        this._hooks.onSpeed(this._index, Math.round(this._slider.value * 100));
    }

    _switchChanged() {
        if (this._updating)
            return;
        if (this._switch.state)
            this._hooks.onAuto(this._index);
        else
            this._hooks.onSpeed(this._index, Math.round(this._slider.value * 100));
    }
});

export default class NbfcExtension {
    enable() {
        this._gen = 0;
        this._rows = [];
        this._errorItem = null;

        this._button = new PanelMenuButton(0.5, 'NBFC');
        this._button.add_child(new FanIcon());
        Main.panel.addToStatusArea('nbfc-linux', this._button);

        this._openId = this._button.menu.connect('open-state-changed',
            (menu, open) => {
                if (open)
                    this._refresh();
            });
        // PopupMenu.open() refuses to open an empty menu, so prime it once.
        this._refresh();
    }

    disable() {
        if (this._openId) {
            this._button.menu.disconnect(this._openId);
            this._openId = 0;
        }
        for (const row of this._rows)
            row.destroy();
        this._rows = [];
        if (this._errorItem) {
            this._errorItem.destroy();
            this._errorItem = null;
        }
        if (this._button) {
            this._button.destroy();
            this._button = null;
        }
        Main.panel.statusArea['nbfc-linux'] = null;
    }

    _refresh() {
        const gen = ++this._gen;
        Service.getStatus().then(text => {
            if (gen !== this._gen)
                return;
            this._applyStatus(text);
        }, e => {
            if (gen !== this._gen)
                return;
            this._applyError(e);
        });
    }

    _applyStatus(text) {
        let fans;
        try {
            fans = JSON.parse(text).Fans;
        } catch (e) {
            this._applyError(e);
            return;
        }
        if (!Array.isArray(fans) || !fans.length) {
            this._applyError(new Error('daemon reported no fans'));
            return;
        }

        if (this._errorItem) {
            this._errorItem.destroy();
            this._errorItem = null;
        }

        if (fans.length !== this._rows.length) {
            for (const row of this._rows)
                row.destroy();
            this._rows = [];
            for (const [i, fan] of fans.entries()) {
                const row = new FanRow(fan, i, {
                    onSpeed: (index, speed) => this._command(Service.setFanSpeed(index, speed)),
                    onAuto: index => this._command(Service.setAuto(index)),
                });
                this._rows.push(row);
                this._button.menu.addMenuItem(row);
            }
            return;
        }

        for (const [i, fan] of fans.entries())
            this._rows[i].setValues(fan);
    }

    _command(promise) {
        promise.catch(e => this._applyError(e));
    }

    _applyError(e) {
        console.warn(`nbfc: ${e.message}`);
        if (this._errorItem)
            return;
        this._errorItem = new PopupMenuItem(e.message);
        this._button.menu.addMenuItem(this._errorItem);
    }
}