pragma Singleton
import QtCore
import QtQuick
import org.kde.kirigami as Kirigami

// Colors, fonts, and pictures shared by every DionysOS screen. The rules are in STYLE.md of the branding repository.
// The colors are those chosen by the user, so that our screens and the apps always match.
QtObject {
    id: theme

    // Set by the screens that lie on a picture (login, lock, loading): they keep the night colors.
    property bool night: false
    property bool painted: true
    // On the login screen: the person who signs in. Each account leaves its look there, for this screen only.
    property string person
    // The default theme: dawn in light mode, dusk in dark mode and on the login screen.
    readonly property string original: pictures + "pictures/dawn.jpg"
    readonly property string originalDark: pictures + "pictures/dusk.jpg"
    property string picture: original
    property string pictureDark: originalDark
    // A personal photo that does not open: deleted, moved, or on a stick that is not plugged in. The default picture replaces it.
    property string lost
    // What the desktop shows now.
    property string shown: picture
    // The sky of the dawn is nearly white: the names on the desktop are dark there.
    readonly property bool pale: shown === original

    readonly property color black: "#000000"
    readonly property color ground: night ? "#2B2824" : system.window
    readonly property color raised: night ? "#3D3934" : system.button
    readonly property color field: night ? "#232120" : system.base
    // Hairlines around fields and between bands.
    readonly property color edge: Qt.alpha(text, 0.12)
    readonly property color text: night ? "#F6F1E8" : system.windowText
    readonly property color dim: mix(text, ground, 0.36)
    property color nightAccent: "#EA7F57"
    readonly property color accent: follows && !night ? system.highlight : nightAccent
    // Dark or white, whichever reads better.
    readonly property color overAccent: luminance(accent) > 0.2 ? "#1F1B14" : "#FFFFFF"
    readonly property bool dark: ground.hslLightness < 0.5
    readonly property color alert: dark ? "#FF8A8A" : "#B3261E"
    readonly property string font: "Alegreya Sans"
    // Animations, in milliseconds. The same switch as the rest of the desktop: "Animations" in Appearance.
    readonly property bool moves: Kirigami.Units.longDuration > 1
    readonly property int brief: moves ? 110 : 0
    readonly property int usual: moves ? 180 : 0
    readonly property string pictures: "file:///usr/share/dionysos/"
    readonly property string paint: pictures + "paint/"

    property SystemPalette system: SystemPalette {}
    // The login screen runs before any session: nobody has chosen its colors.
    readonly property bool follows: Qt.application.name !== "sddm-greeter-qt6" && Qt.application.name !== "sddm-greeter"
    property Settings choice: Settings {
        location: theme.follows ? StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/dionysosrc"
                                : "file:///var/lib/dionysos/look/" + theme.person
        category: "Theme"
    }

    function luminance(color) {
        const linear = value => value <= 0.03928 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4);
        return 0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b);
    }
    function mix(from, to, share) {
        return Qt.rgba(from.r + (to.r - from.r) * share, from.g + (to.g - from.g) * share, from.b + (to.b - from.b) * share, 1);
    }
    // The login screen opens our own pictures only, whatever an account writes.
    function known(file) {
        return follows || /^file:\/\/\/usr\/share\/dionysos\/pictures\/[a-z-]+\.jpg$/.test(file) ? file : "";
    }
    function read() {
        choice.sync();
        painted = choice.value("paint", "on") === "on";
        picture = known(choice.value("picture", "")) || original;
        if (picture === lost) {
            picture = original;
        }
        pictureDark = known(choice.value("pictureDark", "")) || (picture === original ? originalDark : "");
        shown = choice.value("mode", "light") === "dark" && pictureDark || picture;
        const color = String(choice.value("nightAccent", ""));
        nightAccent = /^#[0-9A-F]{6}$/i.test(color) ? color : "#EA7F57";
    }

    // dionysos-theme writes the choice first, then changes the colors.
    onGroundChanged: read()
    onAccentChanged: if (follows) { read(); }
    onLostChanged: read()
    onPersonChanged: Qt.callLater(read) // once the settings point to the other file
    Component.onCompleted: read()
}
