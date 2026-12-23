// Windows rise into place when they open and sink when they close.
// SPDX-License-Identifier: GPL-2.0-or-later
"use strict";

const OWN_ANIMATION = ["ksmserver", "ksplashqml", "spectacle", "org.kde.spectacle"];

function moves(window) {
    if (effects.hasActiveFullScreenEffect || !window.visible || window.popupWindow || window.lockScreen || window.outline) {
        return false;
    }
    const names = window.windowClass.split(" ");
    if (names.some(name => OWN_ANIMATION.includes(name))) {
        return false;
    }
    // The panel and its menus belong to plasmashell; only its settings windows have a title bar.
    return window.hasDecoration || (!names.includes("plasmashell") && window.managed && (window.normalWindow || window.dialog));
}

effects.windowAdded.connect(window => {
    if (!moves(window) || effect.isGrabbed(window, Effect.WindowAddedGrabRole)) {
        return;
    }
    window.rise = animate({
        window: window,
        duration: animationTime(220),
        curve: QEasingCurve.OutCubic,
        animations: [
            { type: Effect.Translation, from: { value1: 0, value2: 36 }, to: { value1: 0, value2: 0 } },
            { type: Effect.Scale, from: 0.94, to: 1 },
            { type: Effect.Opacity, from: 0, to: 1, duration: animationTime(110) },
        ],
    });
});

effects.windowClosed.connect(window => {
    if (window.windowClass === "ksplashqml ksplashqml") {
        // The desktop behind shows the same picture: only the taskbar seems to appear.
        animate({ window: window, duration: animationTime(350), type: Effect.Opacity, from: 1, to: 0 });
        return;
    }
    if (!moves(window) || window.skipsCloseAnimation || effect.isGrabbed(window, Effect.WindowClosedGrabRole)) {
        return;
    }
    if (window.rise) {
        cancel(window.rise);
        delete window.rise;
    }
    animate({
        window: window,
        duration: animationTime(140),
        curve: QEasingCurve.InCubic,
        animations: [
            { type: Effect.Translation, from: { value1: 0, value2: 0 }, to: { value1: 0, value2: 24 } },
            { type: Effect.Scale, from: 1, to: 0.95 },
            { type: Effect.Opacity, from: 1, to: 0 },
        ],
    });
});
