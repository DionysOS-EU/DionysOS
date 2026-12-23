import QtQuick
import org.kde.kwin.decoration

// Icon and title on the left; minimize, maximize, and close on the right, up to the corner of the screen.
Decoration {
    id: root

    readonly property bool maximized: decoration.client.maximized
    readonly property int titleHeight: Math.max(32, title.implicitHeight + 12)
    readonly property int shade: 40

    Component.onCompleted: {
        borders.setBorders(1);
        borders.setTitle(titleHeight);
        maximizedBorders.setTitle(titleHeight);
        extendedBorders.setAllBorders(5);
        padding.setAllBorders(shade);
        decoration.installTitleItem(bar);
    }

    DecorationOptions {
        id: options
        deco: decoration
    }
    // The colors of DecorationOptions stay those of the start of the session.
    SystemPalette { id: colors }

    BorderImage {
        anchors.fill: parent
        visible: !root.maximized
        source: "shadow.svg"
        border { left: 56; right: 56; top: 56; bottom: 56 }
        opacity: decoration.client.active ? 1 : 0.55
    }

    Rectangle {
        id: frame
        anchors { fill: parent; margins: root.maximized ? 0 : root.shade }
        topLeftRadius: root.maximized ? 0 : 8
        topRightRadius: topLeftRadius
        color: colors.window
        border { width: root.maximized ? 0 : 1; color: Qt.tint(colors.window, Qt.alpha(colors.windowText, 0.18)) }

        Item {
            id: bar
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: root.titleHeight

            MenuButton {
                id: icon
                anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                width: 16
                height: 16
            }
            Text {
                id: title
                anchors { left: icon.right; leftMargin: 9; right: buttons.left; rightMargin: 9; verticalCenter: parent.verticalCenter }
                // "Letter — KWrite" becomes "Letter": the icon already tells the app.
                text: decoration.client.caption.replace(/ — [^—]+$/, "")
                textFormat: Text.PlainText
                color: colors.windowText
                opacity: decoration.client.active ? 1 : 0.6
                font: options.titleFont
                elide: Text.ElideRight
            }
            Row {
                id: buttons
                anchors { right: parent.right; top: parent.top; bottom: parent.bottom }

                WindowButton { buttonType: DecorationOptions.DecorationButtonMinimize; visible: decoration.client.minimizeable }
                WindowButton { buttonType: DecorationOptions.DecorationButtonMaximizeRestore; visible: decoration.client.maximizeable }
                WindowButton { buttonType: DecorationOptions.DecorationButtonClose; corner: frame.topRightRadius }
            }
        }
    }
}
