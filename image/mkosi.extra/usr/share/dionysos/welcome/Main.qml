import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.plasma.plasma5support as P5Support
import DionysOS
import "texts.js" as Texts

ApplicationWindow {
    id: window

    readonly property var t: Texts.forLanguage(Qt.locale().name)
    property int step: 0
    property int stepBefore: 0
    property bool online: false
    property var states: ({})
    readonly property bool installing: Object.values(states).includes("installing")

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

    function run(command) {
        shell.connectSource(command);
    }

    function advance() {
        step === 5 ? Qt.quit() : step++;
    }

    Shortcut {
        sequences: ["Return", "Enter"]
        onActivated: window.advance()
    }

    function install() {
        run("systemd-run --user --collect --quiet --unit=dionysos-install-apps /usr/libexec/dionysos/install-apps " + apps.chosen.join(" "));
        apps.chosen = [];
    }

    P5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source);
            const output = data.stdout.trim();
            if (source.startsWith("nmcli")) {
                window.online = output === "full" || output === "unknown";
            } else if (source.startsWith("cat")) {
                const next = {};
                for (const line of output.split("\n").filter(Boolean)) {
                    const [app, state] = line.split(" ");
                    next[app] = state;
                }
                window.states = next;
            }
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            window.run("nmcli --terse --fields CONNECTIVITY general");
            window.run("cat \"$XDG_RUNTIME_DIR/dionysos-apps\"");
        }
    }

    component Paragraph: Label {
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        color: Theme.text
        font.pixelSize: 18
        lineHeight: 1.2
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Steps { step: window.step }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 44
            Layout.bottomMargin: 28
            spacing: 20

            Label {
                id: heading
                Layout.fillWidth: true
                text: window.t.steps[window.step].title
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
                    Paragraph { text: window.t.steps[0].text }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout {
                    spacing: 20
                    Paragraph { text: window.online ? window.t.steps[1].online : window.t.steps[1].offline }
                    Button {
                        visible: !window.online
                        text: window.t.steps[1].action
                        onClicked: window.run("systemsettings kcm_networkmanagement")
                    }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout {
                    spacing: 14
                    Repeater {
                        model: window.t.steps[2].keys
                        RowLayout {
                            required property var modelData
                            Label {
                                Layout.preferredWidth: 190
                                text: parent.modelData[0]
                                color: Theme.text
                                font.pixelSize: 18
                                font.bold: true
                            }
                            Label {
                                text: parent.modelData[1]
                                color: Theme.dim
                                font.pixelSize: 18
                            }
                        }
                    }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout {
                    spacing: 14
                    Apps {
                        id: apps
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        states: window.states
                    }
                    RowLayout {
                        spacing: 14
                        Button {
                            text: window.t.steps[3].install + (apps.chosen.length ? " (" + apps.chosen.length + ")" : "")
                            enabled: window.online && apps.chosen.length > 0 && !window.installing
                            onClicked: window.install()
                        }
                        Label {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            color: Theme.dim
                            font.pixelSize: 16
                            text: !window.online ? window.t.steps[3].offline
                                : window.installing ? window.t.steps[3].background : ""
                        }
                    }
                }

                ColumnLayout {
                    Paragraph { text: window.t.steps[4].text }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout {
                    Paragraph { text: window.t.steps[5].text }
                    Item { Layout.fillHeight: true }
                }
            }

            RowLayout {
                Button {
                    visible: window.step > 0
                    text: window.t.back
                    onClicked: window.step--
                }
                Item { Layout.fillWidth: true }
                Button {
                    text: window.step === 5 ? window.t.finish : window.t.next
                    highlighted: true
                    focus: true
                    onClicked: window.advance()
                }
            }
        }
    }
}
