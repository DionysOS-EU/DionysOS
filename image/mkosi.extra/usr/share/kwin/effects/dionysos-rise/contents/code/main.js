// Every window, menu, and notification comes from the place it belongs to, and goes back there.
// SPDX-License-Identifier: GPL-2.0-or-later
"use strict";

// These draw their own arrival.
const OWN_ANIMATION = ["ksmserver", "ksmserver-logout-greeter", "kscreenlocker_greet", "ksplashqml", "spectacle", "org.kde.spectacle"];

// Pixels, sizes, and milliseconds. A menu of the taskbar comes up from it, a notification comes from the right side.
const KINDS = {
    window: { y: 36, scale: 0.94, open: 220, fade: 110, closeY: 24, closeScale: 0.95, close: 140 },
    panel: { y: 40, open: 200, fade: 130, closeY: 32, close: 130 },
    notice: { x: 90, open: 220, fade: 160, closeX: 90, close: 170 },
    level: { y: 24, open: 160, fade: 120, closeY: 12, close: 160 },
    menu: { y: 8, open: 120, fade: 90, close: 90 },
    plain: { open: 100, fade: 100, close: 100 },
};

function kindOf(window) {
    if (effects.hasActiveFullScreenEffect || !window.visible || window.lockScreen) {
        return null;
    }
    const names = window.windowClass.split(" ");
    if (names.some(name => OWN_ANIMATION.includes(name))) {
        return null;
    }
    if (window.appletPopup) {
        return KINDS.panel;
    }
    if (window.notification || window.criticalNotification) {
        return KINDS.notice;
    }
    if (window.onScreenDisplay) {
        return KINDS.level;
    }
    if (window.popupMenu || window.dropdownMenu || window.comboBox) {
        return KINDS.menu;
    }
    if (window.popupWindow || window.outline || window.tooltip) {
        return KINDS.plain;
    }
    // The taskbar belongs to plasmashell; only its settings windows have a title bar.
    const ordinary = window.hasDecoration || (!names.includes("plasmashell") && window.managed && (window.normalWindow || window.dialog));
    return ordinary ? KINDS.window : null;
}

function move(window, kind, opens) {
    const [x, y, scale] = opens ? [kind.x, kind.y, kind.scale] : [kind.closeX, kind.closeY, kind.closeScale];
    const away = { value1: x ?? 0, value2: y ?? 0 };
    const there = { value1: 0, value2: 0 };
    const animations = [{ type: Effect.Opacity, from: opens ? 0 : 1, to: opens ? 1 : 0, duration: animationTime(opens ? kind.fade : kind.close) }];
    if (x || y) {
        animations.push({ type: Effect.Translation, from: opens ? away : there, to: opens ? there : away });
    }
    if (scale) {
        animations.push({ type: Effect.Scale, from: opens ? scale : 1, to: opens ? 1 : scale });
    }
    return animate({
        window: window,
        duration: animationTime(opens ? kind.open : kind.close),
        curve: opens ? QEasingCurve.OutCubic : QEasingCurve.InCubic,
        animations: animations,
    });
}

// Sent to a side, a corner, or another place: the window glides there. The effect "maximize" does the same for the whole screen.
function glides(window) {
    return window.visible && window.normalWindow && !window.move && !window.resize && !window.fullScreen && !window.maximizes && !window.rise;
}

function keep(window) {
    if (glides(window) && !window.old) {
        window.old = animate({ window: window, duration: animationTime(220), type: Effect.CrossFadePrevious, from: 0, to: 1, curve: QEasingCurve.OutCubic });
    }
}

function glide(window, before) {
    const after = window.geometry;
    const far = ["x", "y", "width", "height"].some(side => Math.abs(after[side] - before[side]) > 40);
    if (!far || !glides(window)) {
        if (window.old) {
            cancel(window.old);
            delete window.old;
        }
        return;
    }
    if (window.glide) {
        cancel(window.glide);
    }
    window.glide = animate({
        window: window,
        duration: animationTime(220),
        curve: QEasingCurve.OutCubic,
        animations: [
            { type: Effect.Size, from: { value1: before.width, value2: before.height }, to: { value1: after.width, value2: after.height } },
            {
                type: Effect.Translation,
                from: { value1: before.x + before.width / 2 - after.x - after.width / 2, value2: before.y + before.height / 2 - after.y - after.height / 2 },
                to: { value1: 0, value2: 0 },
            },
        ],
    });
}

function watch(window) {
    window.windowMaximizedStateAboutToChange.connect(() => window.maximizes = true);
    window.windowMaximizedStateChanged.connect(() => window.maximizes = false);
    window.windowFrameGeometryAboutToChange.connect(keep);
    window.windowFrameGeometryChanged.connect(glide);
}

function raiseTaskbar(window) {
    animate({
        window: window,
        duration: animationTime(400),
        curve: QEasingCurve.OutCubic,
        type: Effect.Translation,
        from: { value1: 0, value2: window.height },
        to: { value1: 0, value2: 0 },
    });
}

effects.stackingOrder.forEach(watch);
effects.windowAdded.connect(window => {
    watch(window);
    if (window.dock) {
        raiseTaskbar(window);
        return;
    }
    const kind = kindOf(window);
    if (kind && effect.grab(window, Effect.WindowAddedGrabRole)) {
        window.rise = move(window, kind, true);
    }
});

effects.windowClosed.connect(window => {
    if (window.windowClass === "ksplashqml ksplashqml") {
        // The desktop behind shows the same picture: only the icons appear, and the taskbar comes up.
        animate({ window: window, duration: animationTime(350), type: Effect.Opacity, from: 1, to: 0 });
        effects.stackingOrder.filter(other => other.dock).forEach(raiseTaskbar);
        return;
    }
    const kind = window.skipsCloseAnimation ? null : kindOf(window);
    if (kind && effect.grab(window, Effect.WindowClosedGrabRole)) {
        if (window.rise) {
            cancel(window.rise);
        }
        move(window, kind, false);
    }
});

effect.animationEnded.connect(window => {
    delete window.rise;
    delete window.glide;
    delete window.old;
});
