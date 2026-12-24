import QtQuick
import DionysOS
import org.kde.plasma.components as PlasmaComponents // provides i18nd
import org.kde.plasma.core as PlasmaCore

Rectangle {
    id: root

    readonly property string domain: "plasma-desktop-sddm-theme"
    property int chosen: Math.max(userModel.lastIndex, 0)
    property string message

    width: 1600
    height: 900
    color: Theme.black
    Component.onCompleted: Theme.night = true

    Binding { target: Theme; property: "person"; value: people.count > root.chosen ? people.itemAt(root.chosen).login : "" }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.message = i18nd(root.domain, "Login Failed");
            signIn.retry();
            signIn.refuse();
        }
        function onLoginSucceeded() {
            signIn.leave();
        }
    }

    Dawn {
        id: dawn
        anchors.fill: parent
        opacity: nightReady ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
        // Another person can have another picture.
        onReadyChanged: if (ready && primaryScreen) keep.restart()
    }
    // The kernel shows this picture between this screen and the session: see /usr/libexec/dionysos/keep-night.
    Timer {
        id: keep
        interval: 500
        onTriggered: dawn.grabToImage(shot => shot.saveToFile("/run/dionysos-night/night.ppm"))
    }

    SignIn {
        id: signIn
        focus: true
        person: people.count > root.chosen ? people.itemAt(root.chosen).text : ""
        placeholder: i18nd(root.domain, "Password")
        action: i18nd(root.domain, "Log In")
        message: root.message || (keyboard.capsLock ? i18nd(root.domain, "Caps Lock is on") : "")
        onAccepted: {
            root.message = "";
            sddm.login(people.itemAt(root.chosen)?.login ?? "", password, sessionModel.lastIndex);
        }
    }

    Row {
        anchors { left: parent.left; bottom: parent.bottom; margins: 28 }
        spacing: 18
        opacity: signIn.opacity
        Repeater {
            id: people
            model: userModel
            Quiet {
                required property int index
                required property string name
                required property string realName
                readonly property string login: name

                visible: index !== root.chosen
                text: realName || name
                onClicked: {
                    root.chosen = index;
                    root.message = "";
                    signIn.retry();
                }
            }
        }
    }
    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: 28 }
        spacing: 8
        opacity: signIn.opacity
        Quiet { symbol: "moon"; text: i18ndc(root.domain, "Suspend to RAM", "Sleep"); visible: sddm.canSuspend; onClicked: sddm.suspend() }
        Quiet { symbol: "arrow-clockwise"; text: i18nd(root.domain, "Restart"); visible: sddm.canReboot; onClicked: sddm.reboot() }
        Quiet { symbol: "power"; text: i18nd(root.domain, "Shut Down"); visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
    }
}
