// The look chosen in the installer. The same settings are changed later by theme.js.
const look = ConfigFile("dionysosrc");
look.group = "Theme";
const left = look.readEntry("menu") === "left";

const panel = new Panel;
panel.location = "bottom";
panel.floating = false;
panel.height = 48;

const before = panel.addWidget("org.kde.plasma.panelspacer");
before.currentConfigGroup = ["General"];
before.writeConfig("expanding", !left);
before.writeConfig("length", 0);

panel.addWidget("org.dionysos.start");

const tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("iconSpacing", 0);
// Empty it first: otherwise the icons keep the order of Plasma's own list until the next session.
tasks.writeConfig("launchers", []);
tasks.reloadConfig();
tasks.writeConfig("launchers", [
    "preferred://filemanager",
    "preferred://browser",
    "applications:org.kde.discover.desktop",
    "applications:systemsettings.desktop",
]);
tasks.reloadConfig();

panel.addWidget("org.kde.plasma.panelspacer");

// Our quick settings show these: the tray keeps the icons of the apps, and what is plugged in.
const tray = panel.addWidget("org.kde.plasma.systemtray");
const inside = desktopById(tray.readConfig("SystrayContainmentId"));
if (inside) {
    const ours = ["org.kde.plasma.networkmanagement", "org.kde.plasma.volume", "org.kde.plasma.battery", "org.kde.plasma.brightness", "org.kde.plasma.bluetooth"];
    const kept = ["org.kde.plasma.notifications", "org.kde.plasma.devicenotifier", "org.kde.plasma.keyboardlayout", "org.kde.plasma.printmanager",
                  "org.kde.plasma.cameraindicator", "org.kde.plasma.manage-inputmethod", "org.kde.plasma.clipboard", "org.kde.plasma.mediacontroller"];
    inside.currentConfigGroup = ["General"];
    inside.writeConfig("extraItems", kept);
    inside.writeConfig("knownItems", [...kept, ...ours]);
    inside.reloadConfig();
}
panel.addWidget("org.dionysos.quick");

const clock = panel.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("autoFontAndSize", false);
clock.writeConfig("fontFamily", "Alegreya Sans");
clock.writeConfig("fontWeight", 500);
clock.writeConfig("fontSize", 11);

for (const desktop of desktopsForActivity(currentActivity())) {
    desktop.wallpaperPlugin = "org.dionysos.sunrise";
    desktop.currentConfigGroup = ["Wallpaper", "org.dionysos.sunrise", "General"];
    desktop.writeConfig("Picture", look.readEntry("picture"));
    desktop.writeConfig("PictureDark", look.readEntry("pictureDark"));
    // Icons from top to bottom, by name: "This PC", then the trash.
    desktop.currentConfigGroup = ["General"];
    desktop.writeConfig("arrangement", 1);
    desktop.writeConfig("sortDirsFirst", false);
}
