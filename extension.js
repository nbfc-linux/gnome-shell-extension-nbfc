import Clutter from 'gi://Clutter';
import GObject from 'gi://GObject';
import St from 'gi://St';

import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {Button as PanelMenuButton} from 'resource:///org/gnome/shell/ui/panelMenu.js';
import {PopupBaseMenuItem, PopupMenuItem, Switch} from 'resource:///org/gnome/shell/ui/popupMenu.js';
import {Slider} from 'resource:///org/gnome/shell/ui/slider.js';

import * as Service from './service.js';

const FAN_BLADES = 3;

// Explicit width for the framework slider inside a fan row. The menu row is a
// horizontal St.BoxLayout and the menu's width is the sum of the children's
// natural widths, so the slider's x_expand has no surplus space to grow into:
// it would be allocated barely more than the handle diameter, leaving the
// handle no travel at all (R1 Bug#1 — the handle sat at the same pixel for
// 0% and 100%). An explicit width makes 0-100% drawable and draggable.
const SLIDER_WIDTH = 140;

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
        cr.setSourceRGBA(color.red / 255, color.green / 255,
            color.blue / 255, color.alpha / 255);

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

// Row label: fan index + name from the status, capped at 20 characters.
function fanLabelText(fan, index) {
    const name = fan.Name ?? `Fan ${index}`;
    return (`#${index} ${name}`).slice(0, 20);
}

// Current speed and temperature beside the label; missing or negative values
// stay hidden.
function speedText(fan) {
    if (!(fan.CurrentSpeed >= 0))
        return '';
    return `${Math.round(fan.CurrentSpeed)}%`;
}

function tempText(fan) {
    if (!(fan.Temperature >= 0))
        return '';
    return `${fan.Temperature.toFixed(2)} °C`;
}

// One menu row per fan: name, current speed, temperature, speed slider and
// auto toggle. Fan speed is whole percent (0-100, step 1) everywhere: slider
// position, stored value and commands alike. The framework slider is
// continuous (0..1, no steps), so every drag tick is snapped to the
// whole-percent grid; each change of that whole-percent value issues exactly
// one nbfc command, and repeated ticks on an unchanged value are suppressed
// (tray_spec: one call per value change, no duplicates).
const FanRow = GObject.registerClass(class FanRow extends PopupBaseMenuItem {
    _init(fan, index, hooks) {
        super._init({activate: false});
        this._index = index;
        this._hooks = hooks;
        this._updating = false;
        this._lastPct = -1;

        this._label = new St.Label({
            text: fanLabelText(fan, index),
            y_align: Clutter.ActorAlign.CENTER,
        });
        this.add_child(this._label);

        this._speedLabel = new St.Label({
            text: speedText(fan),
            y_align: Clutter.ActorAlign.CENTER,
        });
        this.add_child(this._speedLabel);

        this._tempLabel = new St.Label({
            text: tempText(fan),
            y_align: Clutter.ActorAlign.CENTER,
        });
        this.add_child(this._tempLabel);

        this._slider = new Slider(this._fraction(fan));
        this._slider.y_align = Clutter.ActorAlign.CENTER;
        // Force a real track width: without this the row's horizontal
        // BoxLayout allocates the slider only its (tiny) natural width, so
        // the handle has no travel (R1 Bug#1).
        this._slider.set_width(SLIDER_WIDTH);
        this._lastPct = this._speed();
        // Every whole-percent value change issues a command, including each
        // step of a drag: one IPC call per value change, no throttling.
        // _speedChanged snaps the continuous value to the whole-percent grid
        // first and suppresses repeats of an unchanged value.
        this._slider.connect('notify::value', () => {
            this._speedChanged();
        });
        this.add_child(this._slider);

        this._switch = new Switch(Boolean(fan.AutoMode));
        this._switch.connect('notify::state', () => this._switchChanged());
        this.add_child(this._switch);
    }

    // Fraction (0..1) for the framework slider from a whole percent
    // (0..100, step 1). The daemon's RequestedSpeed may arrive as a float;
    // round it so the slider only ever rests on integer steps.
    _fraction(fan) {
        const speed = fan.RequestedSpeed ?? 100;
        return Math.min(100, Math.max(0, Math.round(speed))) / 100;
    }

    // Refresh slider, toggle and labels from a fresh daemon status without
    // emitting commands back into the service.
    setValues(fan) {
        this._updating = true;
        this._switch.state = Boolean(fan.AutoMode);
        this._slider.value = this._fraction(fan);
        this._lastPct = this._speed();
        this._updating = false;
        this._label.set_text(fanLabelText(fan, this._index));
        this._speedLabel.set_text(speedText(fan));
        this._tempLabel.set_text(tempText(fan));
    }

    // Whole percent (0..100, step 1) of the current slider position — the
    // only resolution this row ever works with.
    _speed() {
        return Math.min(100, Math.max(0, Math.round(this._slider.value * 100)));
    }

    _speedChanged() {
        if (this._updating)
            return;
        // Snap the framework's continuous fraction to the whole-percent grid,
        // so the handle — and every value passed on — rests on integer steps.
        const pct = this._speed();
        const snapped = pct / 100;
        if (snapped !== this._slider.value) {
            this._updating = true;
            this._slider.value = snapped;
            this._updating = false;
        }
        // One call per value change (tray_spec): a drag tick that stays on
        // the same whole-percent value — including a re-delivered motion
        // event at the same position — must not issue a second command. The
        // auto switch flips together with a real command, so the UI and the
        // daemon never disagree about auto mode.
        if (pct === this._lastPct)
            return;
        this._lastPct = pct;
        this._updating = true;
        this._switch.state = false;
        this._updating = false;
        this._hooks.onSpeed(this._index, pct);
    }

    _switchChanged() {
        if (this._updating)
            return;
        if (this._switch.state)
            this._hooks.onAuto(this._index);
        else
            // Leaving auto re-applies the slider's whole-percent speed.
            this._hooks.onSpeed(this._index, this._speed());
    }
});

export default class NbfcExtension {
    enable() {
        this._gen = 0;
        this._rows = [];
        this._errorItem = null;
        this._readOnlyItem = null;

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
        ++this._gen;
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
        this._updateReadOnlyNotice(false);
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
        let readOnly;
        try {
            const data = JSON.parse(text);
            fans = data.Fans;
            readOnly = data.ReadOnly;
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
            this._updateReadOnlyNotice(false);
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
        } else {
            for (const [i, fan] of fans.entries())
                this._rows[i].setValues(fan);
        }

        this._updateReadOnlyNotice(Boolean(readOnly));
    }

    // Read-only services: an info notice after the fan rows; the controls stay
    // active as usual.
    _updateReadOnlyNotice(show) {
        if (!show) {
            if (this._readOnlyItem) {
                this._readOnlyItem.destroy();
                this._readOnlyItem = null;
            }
            return;
        }
        if (this._readOnlyItem)
            return;
        this._readOnlyItem = new PopupMenuItem('Service is read-only');
        this._button.menu.addMenuItem(this._readOnlyItem);
    }

    // Sets are fire-and-forget: a rejected set shows no feedback in the menu;
    // the message only lands in the journal.
    _command(promise) {
        promise.catch(e => console.warn(`nbfc: ${e.message}`));
    }

    _applyError(e) {
        // The client's error chain carries "connect()" when the socket cannot
        // be reached; that means the daemon is not running.
        const message = e.message && e.message.includes('connect()')
            ? 'NBFC-Linux not running'
            : e.message;
        console.warn(`nbfc: ${message}`);
        this._updateReadOnlyNotice(false);
        if (this._errorItem)
            return;
        this._errorItem = new PopupMenuItem(message);
        this._button.menu.addMenuItem(this._errorItem);
    }
}