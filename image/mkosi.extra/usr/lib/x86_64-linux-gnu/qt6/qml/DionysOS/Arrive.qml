import QtQuick

// Brings a page in, from the side where the person is going: 1 from the right, -1 from the left, 0 in place.
ParallelAnimation {
    id: arrive

    required property list<Item> pages
    property int side: 1

    readonly property Translate shift: Translate {}

    function play(from) {
        side = from;
        restart();
    }

    onPagesChanged: pages.forEach(page => page.transform = [shift])

    NumberAnimation { targets: arrive.pages; property: "opacity"; from: 0; to: 1; duration: Theme.usual }
    NumberAnimation { target: arrive.shift; property: "x"; from: 32 * arrive.side; to: 0; duration: Theme.usual; easing.type: Easing.OutCubic }
}
