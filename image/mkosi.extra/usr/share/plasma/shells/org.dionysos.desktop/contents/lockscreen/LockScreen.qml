// The lock screen. kscreenlocker provides `authenticator`, the two user names, and reads the properties of the root item.
import QtQuick
import DionysOS
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.plasma.private.sessions

Item {
    id: root

    readonly property string domain: "plasma_shell_org.kde.plasma.desktop"
    property string notification
    property bool viewVisible: false
    // After an automatic lock, any key opens the session again for 5 s. Asking for the password is ignored until then.
    property bool locked: false
    property bool suspendToRamSupported: false
    property bool suspendToDiskSupported: false

    signal clearPassword()
    signal notificationRepeated()
    signal suspendToDisk()
    signal suspendToRam()

    implicitWidth: 800
    implicitHeight: 600

    onClearPassword: signIn.password = ""
    onLockedChanged: authenticator.startAuthenticating()
    Component.onCompleted: {
        Theme.night = true;
        authenticator.startAuthenticating();
    }

    Connections {
        target: authenticator
        function onFailed(kind) {
            // Other kinds are fingerprint and smart card readers, which fail silently.
            if (kind === 0) {
                root.notification = i18nd(root.domain, "Unlocking failed");
                signIn.refuse();
                retry.start();
            }
        }
        function onSucceeded() {
            signIn.leave();
            dawn.play(1, 450);
            opened.start();
        }
        function onInfoMessageChanged() {
            root.notification = authenticator.infoMessage;
        }
        function onErrorMessageChanged() {
            root.notification = authenticator.errorMessage;
        }
        function onPromptForSecretChanged() {
            signIn.retry();
        }
    }
    SessionManagement {
        id: session
        onAboutToSuspend: signIn.password = ""
    }
    KeyboardIndicator.KeyState { id: capsLock; key: Qt.Key_CapsLock }
    // The system refuses quick retries; wait as long as it does.
    Timer {
        id: retry
        interval: 3000
        onTriggered: {
            root.notification = "";
            authenticator.startAuthenticating();
            signIn.retry();
        }
    }

    // Opens the session even when nothing is drawn, for example with the screen off.
    Timer {
        id: opened
        interval: 800
        onTriggered: Qt.quit()
    }

    Dawn {
        id: dawn
        anchors.fill: parent
        opacity: nightReady ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.usual } }
        onFinished: Qt.quit()
    }

    SignIn {
        id: signIn
        focus: true
        enabled: !retry.running
        person: kscreenlocker_userName
        placeholder: i18nd(root.domain, "Password")
        action: i18nd(root.domain, "Unlock")
        message: root.notification || (capsLock.locked ? i18nd(root.domain, "Caps Lock is on") : "")
        // Does nothing when the password is already asked for.
        onPasswordChanged: authenticator.startAuthenticating()
        // Many people press Enter to wake the screen: that is not a wrong password.
        onAccepted: if (password) authenticator.respond(password)
    }

    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: 28 }
        spacing: 8
        opacity: signIn.opacity
        Quiet { text: i18nd(root.domain, "Switch &User").replace("&", ""); height: 44; visible: session.canSwitchUser; onClicked: session.switchUser() }
        Quiet { symbol: "moon"; text: i18nd(root.domain, "Slee&p").replace("&", ""); visible: root.suspendToRamSupported; onClicked: root.suspendToRam() }
    }
}
