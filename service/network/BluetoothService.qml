pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth

Singleton {
    id: root

    // ========================================
    // Core Adapter & State
    // ========================================
    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property bool blocked: adapter?.state === BluetoothAdapterState.Blocked
    readonly property bool discovering: adapter?.discovering ?? false
    readonly property int state: adapter?.state ?? 0

    // ========================================
    // Device Collections
    // Use adapter.devices - NOT Bluetooth.devices to avoid namespace issues
    // ========================================
    readonly property var devices: adapter ? adapter.devices : null

    // All devices as a plain array (avoids .values access issues in other components)
    readonly property var allDevices: {
        if (!adapter || !adapter.devices)
            return [];
        return adapter.devices.values;
    }

    readonly property var connectedDevices: {
        if (!adapter || !adapter.devices)
            return [];
        return adapter.devices.values.filter(dev => dev && dev.connected === true && dev.blocked !== true);
    }

    readonly property var pairedDevices: {
        if (!adapter || !adapter.devices)
            return [];
        return adapter.devices.values.filter(dev => {
            return dev && dev.blocked !== true && (dev.paired === true || dev.trusted === true);
        });
    }

    readonly property var availableDevices: {
        if (!adapter || !adapter.devices)
            return [];
        return adapter.devices.values.filter(dev => {
            return dev && dev.blocked !== true && dev.paired !== true && dev.trusted !== true && dev.connected !== true;
        });
    }

    readonly property var allDevicesWithBattery: {
        if (!adapter || !adapter.devices)
            return [];
        return adapter.devices.values.filter(dev => {
            return dev && dev.batteryAvailable === true && dev.battery > 0;
        });
    }

    // ========================================
    // Device Sorting
    // ========================================
    function sortDevices(deviceList) {
        if (!deviceList || deviceList.length === 0)
            return [];
        return [...deviceList].sort((a, b) => {
            // Connected devices first
            const aConnected = a.connected === true ? 1 : 0;
            const bConnected = b.connected === true ? 1 : 0;
            if (aConnected !== bConnected)
                return bConnected - aConnected;

            // Then paired/trusted devices
            const aPaired = (a.paired === true || a.trusted === true) ? 1 : 0;
            const bPaired = (b.paired === true || b.trusted === true) ? 1 : 0;
            if (aPaired !== bPaired)
                return bPaired - aPaired;

            // Then prefer devices with "real" names (containing space and length > 3)
            const aName = a.name || a.deviceName || "";
            const bName = b.name || b.deviceName || "";
            const aHasRealName = aName.includes(" ") && aName.length > 3;
            const bHasRealName = bName.includes(" ") && bName.length > 3;

            if (aHasRealName && !bHasRealName)
                return -1;
            if (!aHasRealName && bHasRealName)
                return 1;

            // Finally alphabetically
            return aName.localeCompare(bName);
        });
    }

    // ========================================
    // Device Icon Mapping (Material Symbols)
    // ========================================
    function getDeviceIcon(device) {
        if (!device)
            return "bluetooth";

        const name = (device.name || device.deviceName || "").toLowerCase();
        const icon = (device.icon || "").toLowerCase();

        if (icon.includes("controller") || icon.includes("gamepad") || name.includes("controller") || name.includes("gamepad")) {
            return "sports_esports";
        }
        if (icon.includes("microphone") || name.includes("microphone")) {
            return "mic";
        }
        if (name.includes("pod") || name.includes("bud") || name.includes("ear") || name.includes("minor")) {
            return "earbuds";
        }
        if (icon.includes("headset") || name.includes("arctis") || name.includes("headset") || name.includes("major")) {
            return "headset_mic";
        }
        if (icon.includes("headphone") || name.includes("headphone")) {
            return "headphones";
        }
        if (icon.includes("mouse") || name.includes("mouse")) {
            return "mouse";
        }
        if (icon.includes("keyboard") || name.includes("keyboard")) {
            return "keyboard";
        }
        if (icon.includes("watch") || name.includes("watch")) {
            return "watch";
        }
        if (icon.includes("speaker") || name.includes("speaker") || name.includes("audio") || name.includes("sound")) {
            return "speaker";
        }
        if (icon.includes("display") || name.includes("tv")) {
            return "tv";
        }
        if (icon.includes("phone") || name.includes("phone") || name.includes("iphone") || name.includes("android") || name.includes("samsung")) {
            return "smartphone";
        }

        return "bluetooth";
    }

    // ========================================
    // Device Info Helpers
    // ========================================
    function getDeviceName(device) {
        if (!device)
            return "Unknown Device";
        return device.name || device.deviceName || "Unknown Device";
    }

    function getStatusString(device) {
        if (!device)
            return "";
        if (device.state === BluetoothDeviceState.Connecting)
            return "Connecting...";
        if (device.state === BluetoothDeviceState.Disconnecting)
            return "Disconnecting...";
        if (device.pairing === true)
            return "Pairing...";
        if (device.blocked === true)
            return "Blocked";
        if (device.connected === true)
            return "Connected";
        if (device.paired === true || device.trusted === true)
            return "Paired";
        return "";
    }

    function isDeviceBusy(device) {
        if (!device)
            return false;
        return device.pairing === true || device.state === BluetoothDeviceState.Connecting || device.state === BluetoothDeviceState.Disconnecting;
    }

    function canConnect(device) {
        if (!device)
            return false;
        return device.connected !== true && device.pairing !== true && device.blocked !== true;
    }

    function canDisconnect(device) {
        if (!device)
            return false;
        return device.connected === true && device.pairing !== true && device.blocked !== true;
    }

    // ========================================
    // Battery Helpers
    // ========================================
    function getBatteryLevel(device) {
        if (!device || !device.batteryAvailable)
            return -1;
        const val = Math.round(device.battery * 100);
        return isNaN(val) ? -1 : val;
    }

    function getBatteryString(device) {
        const level = getBatteryLevel(device);
        if (level < 0)
            return "";
        return "Battery: " + level + "%";
    }

    function getBatteryIcon(device) {
        const level = getBatteryLevel(device);
        if (level < 0)
            return "";
        if (level >= 90)
            return "battery_full";
        if (level >= 75)
            return "battery_5_bar";
        if (level >= 50)
            return "battery_4_bar";
        if (level >= 25)
            return "battery_2_bar";
        if (level >= 10)
            return "battery_1_bar";
        return "battery_alert";
    }

    // ========================================
    // Signal Strength Helpers
    // ========================================
    function getSignalStrength(device) {
        if (!device || device.signalStrength === undefined || device.signalStrength <= 0) {
            return "";
        }
        const signal = device.signalStrength;
        if (signal >= 80)
            return "Excellent";
        if (signal >= 60)
            return "Good";
        if (signal >= 40)
            return "Fair";
        if (signal >= 20)
            return "Poor";
        return "Weak";
    }

    function getSignalIcon(device) {
        if (!device || device.signalStrength === undefined || device.signalStrength <= 0) {
            return "signal_cellular_off";
        }
        const signal = device.signalStrength;
        if (signal >= 80)
            return "signal_cellular_4_bar";
        if (signal >= 60)
            return "signal_cellular_4_bar";
        if (signal >= 40)
            return "signal_cellular_3_bar";
        if (signal >= 20)
            return "signal_cellular_2_bar";
        return "signal_cellular_1_bar";
    }

    // ========================================
    // Device Actions
    // ========================================
    function connectDevice(device) {
        if (!device)
            return;
        console.log("[Bluetooth] Connecting to:", getDeviceName(device));
        device.trusted = true;
        device.connect();
    }

    function disconnectDevice(device) {
        if (!device)
            return;
        console.log("[Bluetooth] Disconnecting:", getDeviceName(device));
        device.disconnect();
    }

    function forgetDevice(device) {
        if (!device)
            return;
        console.log("[Bluetooth] Forgetting:", getDeviceName(device));
        device.trusted = false;
        device.forget();
    }

    // ========================================
    // Adapter Control
    // ========================================
    function setBluetoothEnabled(enabled) {
        if (!adapter) {
            console.warn("[Bluetooth] No adapter available");
            return;
        }
        console.log("[Bluetooth] Setting enabled:", enabled);
        adapter.enabled = enabled;
    }

    function toggleBluetooth() {
        setBluetoothEnabled(!enabled);
    }

    function startDiscovery() {
        if (adapter && adapter.enabled) {
            console.log("[Bluetooth] Starting discovery");
            adapter.discovering = true;
        }
    }

    function stopDiscovery() {
        if (adapter) {
            console.log("[Bluetooth] Stopping discovery");
            adapter.discovering = false;
        }
    }

    function toggleDiscovery() {
        if (adapter) {
            adapter.discovering = !adapter.discovering;
        }
    }

    // ========================================
    // UI State (for popup visibility tracking)
    // ========================================
    property bool bluetoothPopupVisible: false

    // ========================================
    // Auto-discovery on enable
    // ========================================
    Timer {
        id: discoveryTimer
        interval: 1000
        repeat: false
        onTriggered: {
            if (adapter && adapter.enabled && !adapter.discovering) {
                adapter.discovering = true;
            }
        }
    }

    Connections {
        target: adapter
        function onStateChanged() {
            if (!adapter)
                return;
            if (adapter.state === BluetoothAdapterState.Enabled) {
                console.log("[Bluetooth] Adapter enabled, starting discovery timer");
                discoveryTimer.restart();
            }
        }
        function onEnabledChanged() {
            console.log("[Bluetooth] Enabled changed:", adapter?.enabled);
        }
    }

    Connections {
        target: Bluetooth
        function onDefaultAdapterChanged() {
            console.log("[Bluetooth] Default adapter changed");
        }
    }

    Component.onCompleted: {
        console.log("[Bluetooth] Service initialized, adapter:", available ? "available" : "not available");
    }
}
