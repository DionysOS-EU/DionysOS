// Sign out, restart, or shut down. The names of signals and context properties come from ksmserver-logout-greeter.
import QtQuick
import QtQuick.Templates as T
import DionysOS
import org.kde.plasma.private.sessions

Item {
    id: root

    readonly property string domain: "plasma_lookandfeel_org.kde.lookandfeel"
    readonly property bool asksAll: sdtype === ShutdownType.ShutdownTypeDefault
    property int remaining: 30
    property var goal: null

    signal logoutRequested()
    signal haltRequested()
    signal haltUpdateRequested()
    signal suspendRequested(int spdMethod)
    signal rebootRequested()
    signal rebootRequested2(int opt)
    signal rebootUpdateRequested()
    signal cancelRequested()
    signal lockScreenRequested()
    signal cancelSoftwareUpdateRequested()

    width: screenGeometry.width
    height: screenGeometry.height

    // The sun sets, then the session ends. The signals above would close this screen at once and show the desktop again.
    function leave(kind) {
        if (goal !== null) {
            return;
        }
        goal = kind;
        dusk.visible = true;
        dusk.play(0, 900);
        late.start();
    }
    function end() {
        late.stop();
        blocked.start();
        const skipQuestion = 0;
        goal === ShutdownType.ShutdownTypeReboot ? session.requestReboot(skipQuestion)
            : goal === ShutdownType.ShutdownTypeHalt ? session.requestShutdown(skipQuestion) : session.requestLogout(skipQuestion);
    }

    Component.onCompleted: Theme.night = true

    SessionManagement { id: session }
    Timer { id: late; interval: 1500; onTriggered: root.end() }
    // Still here: an app is asking something, for example to save a file. Let it be seen.
    Timer { id: blocked; interval: 2500; onTriggered: root.cancelRequested() }

    Shortcut { sequence: "Escape"; enabled: root.goal === null; onActivated: root.cancelRequested() }
    Timer {
        interval: 1000
        repeat: true
        running: !root.asksAll && root.goal === null
        onTriggered: if (--root.remaining === 0) root.leave(sdtype)
    }

    Rectangle {
        anchors.fill: parent
        color: "#B00B0906"
        NumberAnimation on opacity { from: 0; to: 1; duration: Theme.usual }
        TapHandler { onTapped: root.cancelRequested() }
    }

    component Choice: T.Button {
        id: choice

        required property int kind
        required property string symbol
        property int place: 0
        property real away: 1
        readonly property bool chosen: hovered || visualFocus || highlighted

        implicitWidth: 170
        implicitHeight: 160
        opacity: 1 - away
        scale: down ? 0.95 : 1
        transform: Translate { y: 36 * choice.away }
        Behavior on scale { Brief {} }
        // One after the other, from left to right.
        SequentialAnimation on away {
            PauseAnimation { duration: Theme.moves ? 35 * choice.place : 0 }
            NumberAnimation { to: 0; duration: Theme.usual; easing.type: Easing.OutCubic }
        }
        visible: root.asksAll || sdtype === kind
        highlighted: !root.asksAll
        focus: visible && !root.asksAll
        hoverEnabled: true
        activeFocusOnTab: true
        Keys.onRightPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
        Keys.onLeftPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
        background: Item {
            Rectangle { anchors.fill: parent; radius: 12; color: Theme.ground; border { width: 1; color: Theme.raised } }
            Dab { on: choice.chosen }
        }
        contentItem: Item {
            Symbol { anchors.horizontalCenter: parent.horizontalCenter; y: 34; width: 50; name: choice.symbol; color: choice.chosen ? Theme.overAccent : Theme.text }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 104
                text: choice.text
                color: choice.chosen ? Theme.overAccent : Theme.text
                font { family: Theme.font; pixelSize: 19; weight: choice.chosen ? Font.Bold : Font.Medium }
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 28

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !root.asksAll
            color: Theme.text
            font { family: Theme.font; weight: Font.Bold; pixelSize: 30; features: { "lnum": 1 } }
            text: sdtype === ShutdownType.ShutdownTypeReboot ? i18ndp(root.domain, "Restarting in 1 second", "Restarting in %1 seconds", root.remaining)
                : sdtype === ShutdownType.ShutdownTypeHalt ? i18ndp(root.domain, "Shutting down in 1 second", "Shutting down in %1 seconds", root.remaining)
                : i18ndp(root.domain, "Logging out in 1 second", "Logging out in %1 seconds", root.remaining)
        }
        Grid {
            anchors.horizontalCenter: parent.horizontalCenter
            columns: root.width < 800 ? 2 : 4
            spacing: 18
            Choice {
                kind: -1
                symbol: "moon"
                text: i18ndc(root.domain, "Suspend to RAM", "Slee&p").replace("&", "")
                visible: root.asksAll && spdMethods.SuspendState
                onClicked: root.suspendRequested(2)
            }
            Choice { place: 1; kind: ShutdownType.ShutdownTypeNone; symbol: "sign-out"; text: i18nd(root.domain, "&Log Out").replace("&", ""); onClicked: root.leave(kind) }
            Choice { place: 2; kind: ShutdownType.ShutdownTypeReboot; symbol: "arrow-clockwise"; text: i18nd(root.domain, "&Restart").replace("&", ""); visible: maysd && (root.asksAll || sdtype === kind); onClicked: root.leave(kind) }
            Choice { place: 3; kind: ShutdownType.ShutdownTypeHalt; symbol: "power"; text: i18nd(root.domain, "&Shut Down").replace("&", ""); visible: maysd && (root.asksAll || sdtype === kind); onClicked: root.leave(kind) }
        }
        Quiet {
            anchors.horizontalCenter: parent.horizontalCenter
            text: i18nd(root.domain, "&Cancel").replace("&", "")
            focus: root.asksAll
            onClicked: root.cancelRequested()
        }
    }

    Dawn {
        id: dusk
        anchors.fill: parent
        light: 1
        visible: false
        onFinished: root.end()
        NumberAnimation on opacity { running: dusk.visible; from: 0; to: 1; duration: Theme.usual }
    }
}
