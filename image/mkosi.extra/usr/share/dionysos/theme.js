// Runs inside Plasma: the picture of every screen, and the taskbar centered or on the left.
function apply(look) {
    for (const desktop of desktops()) {
        desktop.wallpaperPlugin = "org.dionysos.sunrise";
        desktop.currentConfigGroup = ["Wallpaper", "org.dionysos.sunrise", "General"];
        desktop.writeConfig("Picture", look.picture);
        desktop.writeConfig("PictureDark", look.night);
        desktop.reloadConfig();
    }
    for (const panel of panels()) {
        const spacer = panel.widgets("org.kde.plasma.panelspacer")[0];
        if (spacer) {
            spacer.currentConfigGroup = ["General"];
            spacer.writeConfig("expanding", !look.left);
            spacer.writeConfig("length", 0);
            spacer.reloadConfig();
        }
    }
}
