import QtQuick
import org.kde.bluezqt as BluezQt
import org.kde.coreaddons as KCoreAddons
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.private.battery
import org.kde.plasma.private.batterymonitor
import org.kde.plasma.private.brightnesscontrolplugin
import org.kde.plasma.private.volume

// What the panel shows and changes, read from the services of Plasma.
Item {
    id: services

    // The panel is open: look for networks.
    property bool watching: false

    readonly property bool hasWifi: devices.wirelessDeviceAvailable
    readonly property bool plane: PlasmaNM.Configuration.airplaneModeEnabled
    readonly property bool wifi: hasWifi && !plane && radios.wirelessEnabled && radios.wirelessHwEnabled
    readonly property string networkIcon: connection.connectionIcon + "-symbolic"
    readonly property bool connecting: connection.connecting
    readonly property alias networks: networks

    readonly property var adapter: BluezQt.Manager.adapters.length ? BluezQt.Manager.adapters[0] : null
    readonly property bool hasBluetooth: adapter !== null
    readonly property bool bluetooth: BluezQt.Manager.bluetoothOperational
    readonly property var paired: BluezQt.Manager.devices.filter(device => device.paired)

    readonly property bool hasBattery: battery.hasCumulative
    readonly property int charge: battery.percent
    readonly property bool charging: battery.state === BatteryControlModel.Charging
    readonly property string remaining: battery.smoothedRemainingMsec > 0
        ? KCoreAddons.Format.formatDuration(battery.smoothedRemainingMsec, KCoreAddons.FormatTypes.HideSeconds | KCoreAddons.FormatTypes.InitialDuration) : ""
    readonly property string batteryIcon: "battery-" + String(Math.round(charge / 10) * 10).padStart(3, "0") + (charging ? "-charging" : "") + "-symbolic"
    readonly property bool saves: profiles.activeProfile === "power-saver"

    readonly property bool hasNight: night.available
    readonly property bool warm: night.enabled && !night.inhibited && night.currentTemperature !== 6500

    readonly property bool hasLight: brightness.isBrightnessAvailable
    readonly property var screens: brightness.displays

    readonly property var sink: PreferredDevice.sink && PreferredDevice.sink.name !== "auto_null" ? PreferredDevice.sink : null
    readonly property real volume: sink ? sink.volume / PulseAudio.NormalVolume : 0
    readonly property bool muted: !sink || sink.muted
    readonly property string soundIcon: "audio-volume-" + (muted || volume === 0 ? "muted" : volume < 0.34 ? "low" : volume < 0.67 ? "medium" : "high") + "-symbolic"
    readonly property alias outputs: outputs

    function setWifi(on) {
        handler.enableWireless(on);
    }
    function join(network, password) {
        if (network.ConnectionState !== PlasmaNM.Enums.Deactivated) {
            handler.deactivateConnection(network.ConnectionPath, network.DevicePath);
        } else if (network.Uuid) {
            handler.activateConnection(network.ConnectionPath, network.DevicePath, network.SpecificPath);
        } else {
            handler.addAndActivateConnection(network.DevicePath, network.SpecificPath, password);
        }
    }
    // Personal networks ask for one password. Plasma opens its own window for the others, such as those of a university.
    function asksPassword(network) {
        const personal = [PlasmaNM.Enums.StaticWep, PlasmaNM.Enums.WpaPsk, PlasmaNM.Enums.Wpa2Psk, PlasmaNM.Enums.SAE];
        return !network.Uuid && personal.includes(network.SecurityType);
    }
    function setPlane(on) {
        handler.enableAirplaneMode(on);
        PlasmaNM.Configuration.airplaneModeEnabled = on;
    }
    function setBluetooth(on) {
        BluezQt.Manager.bluetoothBlocked = !on;
        for (const adapter of BluezQt.Manager.adapters) {
            adapter.powered = on;
        }
    }
    function connectDevice(device) {
        device.connected ? device.disconnectFromDevice() : device.connectToDevice();
    }
    function setSaves(on) {
        profiles.setProfile(on ? "power-saver" : "balanced");
    }
    function setWarm(on) {
        // A schedule chosen in the settings is only paused. Without one, the light stays warm until the next click.
        const constant = 3;
        if (night.enabled && night.mode !== constant) {
            night.toggleInhibition();
        } else {
            run("kwriteconfig6 --notify --file kwinrc --group NightColor --key Mode Constant && "
                + "kwriteconfig6 --notify --file kwinrc --group NightColor --key Active --type bool " + on);
        }
    }
    function setLight(screen, value) {
        brightness.setBrightness(screen, value);
    }
    function setVolume(share) {
        if (sink) {
            sink.volume = Math.round(share * PulseAudio.NormalVolume);
            sink.muted = share === 0;
        }
    }
    function mute() {
        if (sink) {
            sink.muted = !sink.muted;
        }
    }
    function run(command) {
        shell.connectSource(command);
    }

    PlasmaNM.Handler { id: handler }
    PlasmaNM.EnabledConnections { id: radios }
    PlasmaNM.AvailableDevices { id: devices }
    PlasmaNM.NetworkStatus { id: status }
    PlasmaNM.ConnectionIcon { id: connection; connectivity: status.connectivity }
    KItemModels.KSortFilterProxyModel {
        id: networks
        sourceModel: PlasmaNM.AppletProxyModel { sourceModel: PlasmaNM.NetworkModel {} }
        filterRowCallback: (row, parent) => sourceModel.data(sourceModel.index(row, 0, parent), sourceModel.KItemModels.KRoleNames.role("Type")) === PlasmaNM.Enums.Wireless
    }
    Timer {
        interval: 10200
        repeat: true
        running: services.watching && services.wifi
        triggeredOnStart: true
        onTriggered: handler.requestScan()
    }
    BatteryControlModel { id: battery }
    PowerProfilesControl { id: profiles; isSilent: true }
    NightLightControl { id: night }
    ScreenBrightnessControl { id: brightness; isSilent: true }
    PulseObjectFilterModel {
        id: outputs
        filterOutInactiveDevices: true
        sourceModel: SinkModel {}
    }
    P5Support.DataSource { id: shell; engine: "executable"; onNewData: source => disconnectSource(source) }
}
