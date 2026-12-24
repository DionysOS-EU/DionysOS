import QtCore
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.plasma.plasma5support as P5Support
import DionysOS
import "texts.js" as Texts

// Pages: 0 language, 1 network, 2 account, 3 look, 4 apps, 5 disk, 6 confirmation, 7 progress.
// Runs only during a trial from a USB stick: it changes the keyboard of the session at once.
ApplicationWindow {
    id: window

    readonly property var language: Texts.languages[languageBox.currentIndex]
    readonly property var t: language[1].startsWith("fr") ? Texts.fr : Texts.en
    // Holds the password: a folder that only this account can open.
    readonly property url answersFile: StandardPaths.writableLocation(StandardPaths.RuntimeLocation) + "/dionysos-answers.json"
    property int step: 0
    property int stepBefore: 0
    property bool online: false
    property var disks: null
    property var chosen: null
    property string progress: ""
    property string reason: ""
    readonly property bool erases: chosen !== null && chosen.mode === "whole" && !chosen.disk.empty
    readonly property bool ready: step === 2 ? nameField.text.trim() !== "" && passwordField.text !== ""
                                               && passwordField.text === againField.text
                                : step === 5 ? chosen !== null
                                : step === 6 ? !erases || understood.checked : true

    title: t.title
    width: 900
    height: 640
    minimumWidth: 820
    minimumHeight: 620
    color: Theme.ground
    font.family: Theme.font
    visible: true

    onStepChanged: {
        arrive.play(step > stepBefore ? 1 : -1);
        stepBefore = step;
    }
    Arrive { id: arrive; pages: [heading, page] }

    function gigabytes(size) {
        return Math.round(size / 1e9) + (t === Texts.fr ? " Go" : " GB");
    }

    function diskName(disk) {
        return (disk.model || t.unnamedDisk) + ", " + gigabytes(disk.size)
            + (disk.windows ? ", Windows" : disk.empty ? ", " + t.empty : "");
    }

    function advance() {
        if (!ready) {
            return;
        }
        if (step === 6) {
            start();
        } else if (step === 4) {
            apps.keep();
            disks = null;
            chosen = null;
            shell.connectSource("pkexec /usr/libexec/dionysos/install-system disks");
        }
        step++;
        if (step === 2) {
            nameField.forceActiveFocus();
        } else if (step === 3) {
            looks.suggest(language[1].slice(3).toLowerCase());
        }
    }

    function start() {
        const answers = {
            locale: language[1] + ".UTF-8", keyboard: keyboardBox.layout, timezone: language[3],
            name: nameField.text.trim(), user: Texts.accountName(nameField.text), password: passwordField.text,
            mode: chosen.mode, disk: chosen.disk.path, serial: chosen.disk.serial, size: chosen.disk.size,
        };
        const file = new XMLHttpRequest();
        progress = "copy";
        // The file is complete only once the request is done.
        file.onreadystatechange = () => {
            if (file.readyState === XMLHttpRequest.DONE) {
                shell.connectSource("pkexec /usr/libexec/dionysos/install-system run \"$XDG_RUNTIME_DIR/dionysos-answers.json\""
                                    + " > \"$XDG_RUNTIME_DIR/dionysos-install\" 2> \"$XDG_RUNTIME_DIR/dionysos-install.log\""
                                    + " || { tail -n 1 \"$XDG_RUNTIME_DIR/dionysos-install.log\"; exit 1; }");
            }
        };
        file.open("PUT", answersFile);
        file.send(JSON.stringify(answers));
    }

    P5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source);
            const output = data.stdout.trim();
            if (source.startsWith("nmcli")) {
                window.online = output === "full" || output === "unknown";
            } else if (source.startsWith("tail") && window.progress !== "done" && window.progress !== "failed") {
                window.progress = output || window.progress;
            } else if (source.endsWith("disks")) {
                window.disks = data["exit code"] === 0 ? JSON.parse(output) : [];
            } else if (source.includes("install-system run")) {
                window.progress = data["exit code"] === 0 ? "done" : "failed";
                window.reason = output;
            }
        }
    }

    Timer {
        interval: 1000
        running: window.step === 1 || window.step === 7
        repeat: true
        triggeredOnStart: true
        onTriggered: window.step === 7 ? shell.connectSource("tail -n 1 \"$XDG_RUNTIME_DIR/dionysos-install\"")
                                       : shell.connectSource("nmcli --terse --fields CONNECTIVITY general")
    }

    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: window.step < 6
        onActivated: window.advance()
    }

    component Paragraph: Label {
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        color: Theme.text
        font.pixelSize: 18
        lineHeight: 1.2
    }
    component Note: Label {
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        color: Theme.dim
        font.pixelSize: 16
        lineHeight: 1.15
    }

    ButtonGroup { id: places }

    component Place: RadioButton {
        id: place
        required property var disk
        required property string mode
        Layout.fillWidth: true
        ButtonGroup.group: places
        checked: window.chosen !== null && window.chosen.disk.path === disk.path && window.chosen.mode === mode
        onClicked: {
            understood.checked = false;
            window.chosen = { disk: disk, mode: mode };
        }
        text: mode === "whole" ? window.t.whole : disk.windows ? window.t.besideWindows : window.t.beside
        indicator: Mark { control: place; round: true }
        contentItem: ColumnLayout {
            spacing: 2
            Label {
                Layout.leftMargin: place.indicator.width + 10
                text: place.text
                color: Theme.text
                font.pixelSize: 17
            }
            Label {
                Layout.leftMargin: place.indicator.width + 10
                text: place.mode === "beside" ? window.t.besideText : place.disk.empty ? "" : window.t.wholeText
                visible: text !== ""
                color: place.mode === "whole" ? Theme.alert : Theme.dim
                font.pixelSize: 16
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Steps { count: 8; step: window.step === 7 && window.progress !== "done" ? 6 : window.step }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 44
            Layout.bottomMargin: 28
            spacing: 20

            Label {
                id: heading
                Layout.fillWidth: true
                text: [window.t.language, window.t.network, window.t.account, window.t.look, window.t.apps, window.t.disk, window.t.confirm,
                       window.progress === "done" ? window.t.done
                       : window.progress === "failed" ? window.t.failed : window.t.working][window.step]
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 36
                font.weight: Font.Bold
                wrapMode: Text.WordWrap
            }

            StackLayout {
                id: page
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: window.step

                ColumnLayout {
                    spacing: 12
                    Paragraph { text: window.t.languageText }
                    Note { text: window.t.languageLabel }
                    ComboBox {
                        id: languageBox
                        Layout.preferredWidth: 320
                        model: Texts.languages.map(language => language[0])
                        Component.onCompleted: currentIndex = Math.max(0,
                            Texts.languages.findIndex(language => language[1] === Qt.locale().name))
                    }
                    Note { text: window.t.keyboardLabel }
                    ComboBox {
                        id: keyboardBox
                        Layout.preferredWidth: 320
                        readonly property string layout: Texts.keyboards[currentIndex]?.layout ?? ""
                        model: Texts.keyboards.map(keyboard => Qt.locale(keyboard.locale).nativeTerritoryName)
                        currentIndex: Texts.keyboards.findIndex(keyboard => keyboard.layout === window.language[2])
                        onLayoutChanged: if (layout) {
                            shell.connectSource("/usr/libexec/dionysos/trial-keyboard " + layout);
                        }
                    }
                    TextField {
                        Layout.preferredWidth: 320
                        placeholderText: window.t.keyboardTest
                    }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout {
                    spacing: 20
                    Paragraph { text: window.online ? window.t.online : window.t.offline }
                    Button {
                        visible: !window.online
                        text: window.t.networkAction
                        onClicked: shell.connectSource("systemsettings kcm_networkmanagement")
                    }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout {
                    spacing: 12
                    Paragraph { text: window.t.accountText }
                    Note { text: window.t.name }
                    TextField { id: nameField; Layout.preferredWidth: 320; maximumLength: 60 }
                    Note { text: window.t.password }
                    TextField { id: passwordField; Layout.preferredWidth: 320; echoMode: TextInput.Password }
                    Note { text: window.t.again }
                    TextField { id: againField; Layout.preferredWidth: 320; echoMode: TextInput.Password }
                    Note {
                        readonly property bool mismatch: againField.text !== "" && againField.text !== passwordField.text
                        color: mismatch ? Theme.alert : Theme.dim
                        text: mismatch ? window.t.mismatch : window.t.keep
                    }
                    Item { Layout.fillHeight: true }
                }

                Looks { id: looks; language: window.language[1] }

                ColumnLayout {
                    spacing: 14
                    Paragraph { text: window.t.appsText }
                    Apps { id: apps; language: window.language[1]; Layout.fillWidth: true; Layout.fillHeight: true }
                }

                ColumnLayout {
                    spacing: 14
                    Paragraph {
                        visible: window.disks === null || window.disks.every(disk => !disk.whole)
                        text: window.disks === null ? window.t.reading : window.t.none
                    }
                    Repeater {
                        model: (window.disks ?? []).filter(disk => disk.whole)
                        ColumnLayout {
                            id: entry
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 8
                            Label {
                                text: window.diskName(entry.modelData)
                                color: Theme.text
                                font.pixelSize: 18
                                font.bold: true
                            }
                            Place { disk: entry.modelData; mode: "beside"; visible: entry.modelData.beside }
                            Note { text: window.t.shrink; visible: entry.modelData.windows && !entry.modelData.beside }
                            Place { disk: entry.modelData; mode: "whole" }
                        }
                    }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout {
                    spacing: 20
                    Paragraph {
                        text: window.chosen === null ? "" : window.chosen.mode === "beside" ? window.t.confirmBeside
                            : window.erases ? window.t.confirmWhole : window.t.confirmEmpty
                    }
                    Label {
                        text: window.chosen ? window.diskName(window.chosen.disk) : ""
                        color: window.erases ? Theme.alert : Theme.text
                        font.pixelSize: 20
                        font.bold: true
                    }
                    CheckBox {
                        id: understood
                        visible: window.erases
                        text: window.t.understood
                        indicator: Mark { control: understood }
                        contentItem: Label {
                            leftPadding: 32
                            text: understood.text
                            color: Theme.text
                            font.pixelSize: 18
                        }
                    }
                    Note { text: window.t.unencrypted }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout {
                    spacing: 20
                    Paragraph {
                        text: window.progress === "done" ? window.t.doneText
                            : window.progress === "failed" ? window.t.failedText : window.t.workingText
                    }
                    Paragraph { text: window.t.progress[window.progress] ?? "" }
                    Waiting { visible: window.step === 7 && window.progress !== "done" && window.progress !== "failed" }
                    Note { visible: window.reason !== ""; text: window.t.detail + window.reason }
                    Item { Layout.fillHeight: true }
                }
            }

            RowLayout {
                Button {
                    visible: window.step > 0 && window.step < 7
                    text: window.t.back
                    onClicked: window.step--
                }
                Item { Layout.fillWidth: true }
                Button {
                    visible: window.step < 7
                    enabled: window.ready
                    highlighted: true
                    text: window.step === 6 ? window.t.install : window.t.next
                    onClicked: window.advance()
                }
                Button {
                    visible: window.progress === "done" || window.progress === "failed"
                    highlighted: true
                    text: window.t.restart
                    onClicked: shell.connectSource("systemctl reboot")
                }
            }
        }
    }
}
