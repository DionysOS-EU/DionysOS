import QtQuick
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.plasma.plasma5support as P5Support
import "looks.js" as Texts

// Choice of the colors, the picture, and the taskbar of the desktop. Each choice shows at once.
Flickable {
    id: looks

    property string language: Qt.locale().name
    readonly property var t: Texts.forLanguage(language)
    property var pictures: []
    property var look: ({ mode: "light", accent: "picture", id: "dawn", menu: "center", paint: "on" })
    readonly property var shown: pictures.find(entry => entry.id === look.id)
    readonly property color fromPicture: shown ? shown[look.mode + "Accent"] : Theme.accent
    readonly property var swatches: ["#C7573B", "#C98A1E", "#5E9E74", "#2E8C88", "#3B6FC4", "#7A5CD6", "#B8508A", "#66768C"]

    // Size of the display, in "Appearance" only.
    property bool sizes: false
    property real size: 0
    // One change at a time: the last click wins.
    property var waiting: null
    property bool busy: false

    // The default theme, then the one of this country, then the others.
    function suggest(country) {
        const painting = pictures.find(entry => entry.country === country);
        if (painting) {
            pictures = [...new Set([pictures[0], painting, ...pictures])];
        }
    }
    function choose(key, value) {
        look = Object.assign({}, look, { [key]: value });
        set(key, value);
    }
    // Kept by the desktop itself, for every app.
    function set(key, value) {
        waiting = Object.assign({}, waiting, { [key]: value });
        next();
    }
    function next() {
        if (busy || !waiting) {
            return;
        }
        const names = { mode: "--mode", accent: "--accent", id: "--picture", menu: "--menu", paint: "--paint", motion: "--motion", size: "--size" };
        const quoted = value => "'" + String(value).replace(/'/g, "'\\''") + "'";
        busy = true;
        shell.connectSource("dionysos-theme" + Object.keys(waiting).map(key => " " + names[key] + " " + quoted(waiting[key])).join(""));
        waiting = null;
    }

    contentHeight: column.height
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    P5Support.DataSource {
        engine: "executable"
        connectedSources: looks.sizes ? ["kscreen-doctor --json"] : []
        onNewData: (source, data) => {
            disconnectSource(source);
            looks.size = JSON.parse(data.stdout).outputs.find(screen => screen.enabled)?.scale ?? 0;
        }
    }
    P5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: source => {
            disconnectSource(source);
            looks.busy = false;
            looks.next();
        }
    }
    Component.onCompleted: {
        const file = new XMLHttpRequest();
        file.onreadystatechange = () => {
            if (file.readyState === XMLHttpRequest.DONE) {
                pictures = JSON.parse(file.responseText);
            }
        };
        file.open("GET", Theme.pictures + "pictures/pictures.json");
        file.send();
        const saved = {};
        for (const key in look) {
            // A comma, in the name of a photo, makes a list of it.
            saved[key] = String(Theme.choice.value(key, look[key]));
        }
        look = saved;
    }

    component Title: Text {
        color: Theme.text
        font { family: Theme.font; pixelSize: 19; weight: Font.Bold }
    }
    component Ring: Rectangle {
        property bool on
        property bool focused
        anchors { fill: parent; margins: -4 }
        color: "transparent"
        border { width: 2; color: focused && !on ? Theme.text : Theme.accent }
        opacity: on || focused ? 1 : 0
        scale: on || focused ? 1 : 1.06
        Behavior on opacity { Brief {} }
        Behavior on scale { Brief {} }
    }
    component Pick: Item {
        id: pick
        property bool on
        property string name
        property real radius: 10
        signal picked()
        activeFocusOnTab: true
        Accessible.role: Accessible.RadioButton
        Accessible.name: name
        Accessible.checked: on
        Accessible.onPressAction: picked()
        Keys.onSpacePressed: picked()
        Keys.onReturnPressed: picked()
        scale: press.pressed ? 0.97 : hover.hovered ? 1.02 : 1
        Behavior on scale { Brief {} }
        Ring { on: pick.on; focused: pick.activeFocus; radius: pick.radius + 4 }
        HoverHandler { id: hover }
        TapHandler { id: press; onTapped: pick.picked() }
    }
    // A small desktop with the choices made so far.
    component Preview: Item {
        id: preview
        readonly property bool dark: looks.look.mode === "dark"
        readonly property bool aside: looks.look.menu === "left"
        property color ground: dark ? "#2B2824" : "#F7F2E8"
        property color ink: dark ? "#F6F1E8" : "#1F1B14"
        property color accent: looks.look.accent === "picture" ? looks.fromPicture : looks.look.accent
        Behavior on ground { ColorAnimation { duration: Theme.usual } }
        Behavior on ink { ColorAnimation { duration: Theme.usual } }
        Behavior on accent { ColorAnimation { duration: Theme.usual } }

        Image {
            anchors.fill: parent
            source: !looks.pictures.length ? "" : Theme.pictures + "pictures/" + (preview.dark && looks.shown?.darkThumb || (looks.shown ?? looks.pictures[0]).thumb)
            fillMode: Image.PreserveAspectCrop
        }
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 14
            color: preview.ground
            Row {
                x: preview.aside ? 6 : (parent.width - width) / 2
                Behavior on x { NumberAnimation { duration: Theme.usual; easing.type: Easing.OutCubic } }
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Repeater { model: 5; Rectangle { required property int index; width: 6; height: 6; radius: 2; color: index === 0 ? preview.accent : preview.ink; opacity: index === 0 ? 1 : 0.6 } }
            }
        }
        Rectangle {
            x: preview.aside ? 6 : (parent.width - width) / 2
            Behavior on x { NumberAnimation { duration: Theme.usual; easing.type: Easing.OutCubic } }
            y: parent.height - 14 - height - 6
            width: parent.width * 0.44
            height: parent.height * 0.62
            radius: 4
            color: preview.ground
            Rectangle { anchors.right: parent.right; width: looks.look.paint === "on" ? parent.width : 0; Behavior on width { NumberAnimation { duration: Theme.usual } } height: 5; topLeftRadius: 4; topRightRadius: 4; color: preview.accent }
            Grid {
                x: (parent.width - width) / 2
                y: 18
                columns: 4
                spacing: 7
                Repeater { model: 8; Rectangle { required property int index; width: 9; height: 9; radius: 3; color: index === 1 ? preview.accent : preview.ink; opacity: index === 1 ? 1 : 0.35 } }
            }
        }
        Rectangle { anchors.fill: parent; color: "transparent"; border { width: 1; color: Theme.edge } }
    }

    Column {
        id: column

        x: 6
        width: looks.width - 22
        topPadding: 6
        bottomPadding: 12
        spacing: 16

        Row {
            id: top
            spacing: 26

            Preview { id: small; width: Math.min(270, column.width * 0.36); height: Math.round(width * 0.62) }
            Column {
                width: column.width - small.width - top.spacing
                spacing: 16

                Row {
                    spacing: 14
                    Repeater {
                        model: ["light", "dark"]
                        Pick {
                            id: mode
                            required property string modelData
                            width: 96
                            height: 34
                            radius: 8
                            name: looks.t[modelData]
                            on: looks.look.mode === modelData
                            onPicked: looks.choose("mode", modelData)
                            Rectangle {
                                anchors.fill: parent
                                radius: 8
                                color: mode.modelData === "dark" ? "#2B2824" : "#F7F2E8"
                                border { width: 1; color: Theme.raised }
                                Text { anchors.centerIn: parent; text: mode.name; color: mode.modelData === "dark" ? "#F6F1E8" : "#1F1B14"; font { family: Theme.font; pixelSize: 16; weight: Font.Medium } }
                            }
                        }
                    }
                }
                Flow {
                    width: parent.width
                    spacing: 12
                    Pick {
                        width: 118
                        height: 34
                        radius: 17
                        name: looks.t.fromPicture
                        on: looks.look.accent === "picture"
                        onPicked: looks.choose("accent", "picture")
                        Rectangle {
                            anchors.fill: parent
                            radius: 17
                            color: looks.fromPicture
                            Text { anchors.centerIn: parent; text: looks.t.fromPicture; color: Theme.luminance(looks.fromPicture) > 0.2 ? "#1F1B14" : "white"; font { family: Theme.font; pixelSize: 16; weight: Font.Bold } }
                        }
                    }
                    Repeater {
                        model: looks.swatches
                        Pick {
                            required property string modelData
                            width: 34
                            height: 34
                            radius: 17
                            name: modelData
                            on: looks.look.accent === modelData
                            onPicked: looks.choose("accent", modelData)
                            Rectangle { anchors.fill: parent; radius: 17; color: parent.modelData }
                        }
                    }
                }
                Flow {
                    width: parent.width
                    spacing: 22
                    CheckBox { text: looks.t.paint; checked: looks.look.paint === "on"; onToggled: looks.choose("paint", checked ? "on" : "off") }
                    CheckBox { text: looks.t.left; checked: looks.look.menu === "left"; onToggled: looks.choose("menu", checked ? "left" : "center") }
                    CheckBox { text: looks.t.motion; checked: Theme.moves; onToggled: looks.set("motion", checked ? "on" : "off") }
                }
            }
        }
        Title { visible: looks.size > 0; topPadding: 4; text: looks.t.size }
        Row {
            visible: looks.size > 0
            spacing: 14
            Repeater {
                // What would leave too little room on this screen is not offered.
                model: [1, 1.25, 1.5, 1.75, 2, 2.5, 3].filter(size => size === looks.size || Screen.height * looks.size / size >= 640)
                Pick {
                    id: step
                    required property real modelData
                    width: 72
                    height: 34
                    radius: 8
                    name: Math.round(modelData * 100) + " %"
                    on: looks.size === modelData
                    onPicked: { looks.size = modelData; looks.set("size", modelData); }
                    Rectangle {
                        anchors.fill: parent
                        radius: 8
                        color: Theme.raised
                        Text { anchors.centerIn: parent; text: step.name; color: Theme.text; font { family: Theme.font; pixelSize: 16; weight: Font.Medium } }
                    }
                }
            }
        }
        Item {
            width: parent.width
            height: heading.height + 4
            Title { id: heading; y: 4; text: looks.t.picture }
            Text {
                anchors { left: heading.right; leftMargin: 18; right: parent.right; baseline: heading.baseline }
                text: looks.shown ? [looks.shown.title, looks.shown.year].filter(Boolean).join(", ") : ""
                color: Theme.dim
                font { family: Theme.font; pixelSize: 15 }
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
            }
        }
        Grid {
            id: gallery
            readonly property int size: Math.floor((width - (columns - 1) * spacing) / columns)
            width: parent.width
            columns: Math.max(3, Math.floor(width / 170))
            spacing: 14

            Pick {
                width: gallery.size
                height: Math.round(width * 0.62) + 42
                name: looks.t.mine
                on: looks.look.id.startsWith("/")
                onPicked: file.open()
                Rectangle {
                    width: parent.width
                    height: parent.height - 42
                    radius: 8
                    color: Theme.raised
                    Text { anchors.centerIn: parent; text: "+"; color: Theme.text; font { family: Theme.font; pixelSize: 34 } }
                }
                Text { y: parent.height - 38; text: looks.t.mine; color: Theme.text; font { family: Theme.font; pixelSize: 15 } }
            }
            Repeater {
                model: looks.pictures
                Pick {
                    id: tile
                    required property var modelData
                    width: gallery.size
                    height: Math.round(width * 0.62) + 42
                    name: looks.t.countries[modelData.country] ?? "DionysOS"
                    on: looks.look.id === modelData.id
                    onPicked: looks.choose("id", modelData.id)
                    Image {
                        width: parent.width
                        height: parent.height - 42
                        source: Theme.pictures + "pictures/" + (Theme.dark && tile.modelData.darkThumb || tile.modelData.thumb)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                    Text { y: parent.height - 38; width: parent.width; text: tile.name; color: Theme.text; elide: Text.ElideRight; font { family: Theme.font; pixelSize: 15; weight: Font.Bold } }
                    Text { y: parent.height - 19; width: parent.width; text: tile.modelData.painter ?? ""; color: Theme.dim; elide: Text.ElideRight; font { family: Theme.font; pixelSize: 14 } }
                }
            }
        }
    }
    FileDialog {
        id: file
        nameFilters: ["*.jpg *.jpeg *.png *.webp *.avif"]
        onAccepted: looks.choose("id", decodeURIComponent(String(selectedFile).replace("file://", "")))
    }
    Rectangle {
        parent: looks
        visible: looks.contentHeight > looks.height
        x: looks.width - 5
        y: looks.visibleArea.yPosition * looks.height
        width: 3
        height: looks.visibleArea.heightRatio * looks.height
        radius: 1.5
        color: Theme.dim
        opacity: 0.5
    }
}
