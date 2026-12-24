import QtQuick
import DionysOS

// Grid or list of tiles. The search field keeps the keyboard focus and moves the choice from there.
GridView {
    id: view

    property bool lit: false
    property bool row: false
    property bool detailed: false
    property var run: index => model.trigger(index, "", null)
    // A tile that appears under a still pointer is not chosen.
    readonly property bool awake: visible && !settling.running
    readonly property int columns: Math.max(1, Math.floor(width / cellWidth))

    signal menuAsked(int index)
    signal launched()

    function choose(index) {
        currentIndex = index;
        lit = true;
    }
    function settle() {
        settling.restart();
    }
    // Moves the choice. Returns false when it would leave the view.
    function move(dx, dy) {
        if (!lit) {
            choose(0);
            return count > 0;
        }
        const next = currentIndex + dx + dy * columns;
        if (next < 0 || next >= count) {
            return false;
        }
        choose(next);
        positionViewAtIndex(next, GridView.Contain);
        return true;
    }
    function launch(index) {
        if (index >= 0 && index < count && run(index)) {
            launched();
        }
    }

    onVisibleChanged: settle()
    onContentYChanged: settle()
    Timer { id: settling; interval: 350 }

    clip: true
    boundsBehavior: Flickable.StopAtBounds
    highlightFollowsCurrentItem: false
    keyNavigationEnabled: false

    // An app pinned or removed: the others make room. Results change at each letter, and must not dance.
    add: Transition { enabled: !view.row; Brief { properties: "opacity,scale"; from: 0; to: 1 } }
    remove: Transition { enabled: !view.row; Brief { properties: "opacity,scale"; to: 0 } }
    displaced: Transition { enabled: !view.row; NumberAnimation { properties: "x,y"; duration: Theme.usual; easing.type: Easing.OutCubic } }

    delegate: Tile {
        width: view.cellWidth
        height: view.cellHeight
        row: view.row
        detailed: view.detailed
        activeView: view
        onTriggered: view.launch(index)
        onMenuAsked: view.menuAsked(index)
    }

    Rectangle {
        parent: view
        visible: view.contentHeight > view.height + 1
        x: view.width - 4
        y: view.visibleArea.yPosition * view.height
        width: 3
        height: view.visibleArea.heightRatio * view.height
        radius: 1.5
        color: Theme.dim
        opacity: 0.5
    }
}
