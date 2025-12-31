pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// WiFi Service - Robust implementation with sticky connection state
// Fixes flickering by requiring strong confirmation before showing disconnected
Singleton {
    id: root

    // ========================================
    // Core State Properties
    // ========================================

    // WiFi radio state
    property bool wifiEnabled: true
    property string wifiDevice: ""

    // Network data: Map of SSID -> network object
    property var networks: ({})

    // Connection state - this is the "sticky" confirmed connection
    // Only cleared after multiple consecutive disconnected readings
    property string activeConnection: ""
    property int activeSignal: 0
    property string connectionState: "unknown"

    // Operation states - these trigger animations/UI feedback
    property bool connecting: false
    property string connectingTo: ""
    property string disconnectingFrom: ""
    property string forgettingNetwork: ""

    // Background scan state - does NOT trigger bar animation
    property bool scanning: false
    property bool scanPending: false
    property bool ignoreScanResults: false

    // Error handling
    property string lastError: ""

    // UI visibility state - affects polling frequency
    property bool popupVisible: false

    // Internal state for disconnect confirmation
    // We require 5 consecutive "disconnected" readings before actually disconnecting
    property int _disconnectConfirmCount: 0
    property var _existingProfiles: ({})

    // This holds the last known good connection - even more sticky than activeConnection
    // Used to prevent scan results from incorrectly showing disconnected
    property string _confirmedSSID: ""

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool isIdle: !connecting && disconnectingFrom === "" && forgettingNetwork === ""

    // Animation frame for connecting animation (0-5)
    property int connectingFrame: 0

    // Icon to display in bar widget - uses confirmed state to prevent flickering
    readonly property string barIcon: {
        // WiFi disabled
        if (!wifiEnabled) {
            return "wifi_off";
        }

        // Actively connecting - show animation
        if (connecting && connectingTo !== "") {
            const frame = connectingFrame % 6;
            const levels = [1, 2, 3, 4, 3, 2];
            return signalLevelToIcon(levels[frame]);
        }

        // Use confirmedSSID for display - this is the sticky connection
        if (_confirmedSSID !== "" || activeConnection !== "") {
            return signalLevelToIcon(activeSignal > 0 ? activeSignal : 4);
        }

        // Not connected
        return "signal_wifi_off";
    }

    // ========================================
    // Icon Helper Functions
    // ========================================

    function signalLevelToIcon(level) {
        if (level >= 4)
            return "wifi";
        if (level >= 3)
            return "wifi_2_bar";
        if (level >= 2)
            return "wifi_2_bar";
        if (level >= 1)
            return "wifi_1_bar";
        return "signal_wifi_0_bar";
    }

    function signalPercentToLevel(percent) {
        if (percent >= 80)
            return 4;
        if (percent >= 60)
            return 3;
        if (percent >= 40)
            return 2;
        if (percent >= 20)
            return 1;
        return 0;
    }

    function isSecured(security) {
        return security && security !== "--" && security.trim() !== "";
    }

    // ========================================
    // Initialization
    // ========================================

    Component.onCompleted: {
        console.log("[WiFi] Service started");
        syncWifiState();
        delayedScan(1000);
    }

    // ========================================
    // Timers
    // ========================================

    // Connecting animation timer
    Timer {
        id: connectingAnimTimer
        interval: 250
        repeat: true
        running: root.connecting && root.connectingTo !== ""
        onTriggered: root.connectingFrame = (root.connectingFrame + 1) % 6
        onRunningChanged: {
            if (!running)
                root.connectingFrame = 0;
        }
    }

    // Periodic scan timer - less frequent to reduce flickering
    Timer {
        id: periodicScanTimer
        interval: root.popupVisible ? 20000 : 90000
        running: root.wifiEnabled && !root.scanning
        repeat: true
        onTriggered: root.scan()
    }

    // Connection state monitor - this is the critical one for detecting disconnects
    Timer {
        id: connectionMonitorTimer
        interval: root.popupVisible ? 3000 : 8000
        running: root.wifiEnabled
        repeat: true
        onTriggered: {
            deviceStatusProcess.running = true;
            if (root._confirmedSSID !== "") {
                signalStrengthProcess.running = true;
            }
        }
    }

    // Delayed scan timer
    Timer {
        id: delayedScanTimer
        repeat: false
        onTriggered: root.scan()
    }

    // ========================================
    // Public API
    // ========================================

    function syncWifiState() {
        wifiStateProcess.running = true;
    }

    function setWifiEnabled(enabled) {
        if (wifiEnabled === enabled)
            return;
        wifiToggleProcess.targetState = enabled;
        wifiToggleProcess.running = true;
    }

    function toggleWifi() {
        setWifiEnabled(!wifiEnabled);
    }

    function scan() {
        if (!wifiEnabled)
            return;

        if (scanning) {
            ignoreScanResults = true;
            scanPending = true;
            return;
        }

        scanning = true;
        lastError = "";
        ignoreScanResults = false;

        profileCheckProcess.running = true;
    }

    function delayedScan(ms) {
        delayedScanTimer.interval = ms;
        delayedScanTimer.restart();
    }

    function connect(ssid, password) {
        if (connecting) {
            console.warn("[WiFi] Already connecting to a network");
            return;
        }

        connecting = true;
        connectingTo = ssid;
        lastError = "";

        const network = networks[ssid];
        const hasProfile = network?.existing || false;

        connectProcess.ssid = ssid;
        connectProcess.password = password || "";
        connectProcess.useExisting = hasProfile;
        connectProcess.running = true;
    }

    function disconnect(ssid) {
        if (!ssid)
            ssid = activeConnection || _confirmedSSID;
        if (!ssid) {
            console.warn("[WiFi] No network to disconnect from");
            return;
        }

        disconnectingFrom = ssid;
        disconnectProcess.ssid = ssid;
        disconnectProcess.running = true;
    }

    function forget(ssid) {
        if (!ssid) {
            console.warn("[WiFi] No SSID provided to forget");
            return;
        }

        forgettingNetwork = ssid;
        forgetProcess.ssid = ssid;
        forgetProcess.running = true;
    }

    // ========================================
    // Internal Helpers
    // ========================================

    function _setConnected(ssid) {
        // Set as connected - update both activeConnection and confirmedSSID
        _disconnectConfirmCount = 0;
        _confirmedSSID = ssid;
        activeConnection = ssid;

        // Update networks map
        let nets = {};
        for (let key in networks) {
            nets[key] = Object.assign({}, networks[key]);
            nets[key].connected = (key === ssid);
        }

        if (ssid && !nets[ssid]) {
            nets[ssid] = {
                ssid: ssid,
                security: "--",
                strength: 100,
                signal: activeSignal > 0 ? activeSignal : 4,
                secured: true,
                connected: true,
                existing: true
            };
        }

        networks = nets;
    }

    function _setDisconnected() {
        // Clear connection state
        activeConnection = "";
        _confirmedSSID = "";
        activeSignal = 0;

        // Update networks map
        let nets = {};
        for (let key in networks) {
            nets[key] = Object.assign({}, networks[key]);
            nets[key].connected = false;
        }
        networks = nets;
    }

    // ========================================
    // Process: WiFi State Check
    // ========================================
    Process {
        id: wifiStateProcess
        running: false
        command: ["nmcli", "radio", "wifi"]

        stdout: SplitParser {
            onRead: data => {
                const enabled = data.trim() === "enabled";
                if (root.wifiEnabled !== enabled) {
                    root.wifiEnabled = enabled;
                    console.log("[WiFi] State:", enabled ? "enabled" : "disabled");

                    if (!enabled) {
                        root._setDisconnected();
                        root.networks = ({});
                    }
                }
            }
        }
    }

    // ========================================
    // Process: WiFi Toggle
    // ========================================
    Process {
        id: wifiToggleProcess
        property bool targetState: true
        running: false
        command: ["nmcli", "radio", "wifi", targetState ? "on" : "off"]

        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                root.wifiEnabled = targetState;
                console.log("[WiFi]", targetState ? "Enabled" : "Disabled");

                if (targetState) {
                    root.delayedScan(2000);
                } else {
                    root._setDisconnected();
                    root.networks = ({});
                }
            } else {
                console.error("[WiFi] Failed to toggle state");
                root.syncWifiState();
            }
        }
    }

    // ========================================
    // Process: Device Status Monitor (CRITICAL for connection state)
    // ========================================
    Process {
        id: deviceStatusProcess
        running: false
        command: ["nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "device", "status"]

        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                const lines = data.split("\n");
                let wifiFound = false;
                let currentConnection = "";
                let currentState = "";

                for (const rawLine of lines) {
                    const line = rawLine.trim();
                    if (!line)
                        continue;

                    const parts = line.split(":");
                    if (parts.length < 4)
                        continue;

                    const device = parts[0];
                    const type = parts[1];
                    const state = parts[2];
                    const connection = parts.slice(3).join(":");

                    if (type !== "wifi")
                        continue;

                    wifiFound = true;
                    if (root.wifiDevice !== device)
                        root.wifiDevice = device;

                    currentState = state.toLowerCase();
                    currentConnection = connection;
                    break;
                }

                if (!wifiFound) {
                    root.wifiDevice = "";
                    root.connectionState = "unavailable";
                    return;
                }

                root.connectionState = currentState;

                const isConnected = currentState.startsWith("connected") && currentConnection && currentConnection !== "--";
                const isConnecting = currentState.includes("connecting") || currentState.includes("config");

                if (isConnected) {
                    // We're definitely connected - update state immediately
                    if (root._confirmedSSID !== currentConnection || root.activeConnection !== currentConnection) {
                        console.log("[WiFi] Connected to:", currentConnection);
                        root._setConnected(currentConnection);
                    }
                    root._disconnectConfirmCount = 0;

                    if (root.connecting) {
                        root.connecting = false;
                        root.connectingTo = "";
                    }
                } else if (isConnecting) {
                    // We're in a connecting state - don't touch confirmed connection yet
                    root._disconnectConfirmCount = 0;
                    if (!root.connecting && currentConnection && currentConnection !== "--") {
                        root.connecting = true;
                        root.connectingTo = currentConnection;
                    }
                } else if (root._confirmedSSID !== "") {
                    // We were connected but now nmcli says we're not
                    // Require 5 consecutive readings before believing it
                    root._disconnectConfirmCount++;
                    console.log("[WiFi] Disconnect check:", root._disconnectConfirmCount, "/ 5");

                    if (root._disconnectConfirmCount >= 5) {
                        console.log("[WiFi] Confirmed disconnected from:", root._confirmedSSID);
                        root._setDisconnected();
                        root._disconnectConfirmCount = 0;

                        if (root.connecting) {
                            root.connecting = false;
                            root.connectingTo = "";
                        }
                    }
                    // Otherwise, keep showing as connected (sticky state)
                }
            }
        }
    }

    // ========================================
    // Process: Signal Strength Monitor
    // ========================================
    Process {
        id: signalStrengthProcess
        running: false
        command: ["nmcli", "-t", "-f", "SIGNAL,SSID,IN-USE", "device", "wifi", "list", "--rescan", "no"]

        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                const targetSSID = root._confirmedSSID || root.activeConnection;
                if (!targetSSID)
                    return;

                const lines = data.split("\n");

                for (const line of lines) {
                    const trimmed = line.trim();
                    if (!trimmed)
                        continue;

                    // Format: SIGNAL:SSID:IN-USE
                    const lastColon = trimmed.lastIndexOf(":");
                    if (lastColon === -1)
                        continue;

                    const inUse = trimmed.substring(lastColon + 1);
                    const remaining = trimmed.substring(0, lastColon);
                    const secondLastColon = remaining.lastIndexOf(":");
                    if (secondLastColon === -1)
                        continue;

                    const ssid = remaining.substring(secondLastColon + 1);
                    const signalStr = remaining.substring(0, secondLastColon);

                    // Match either by IN-USE marker or by our confirmed SSID
                    if (inUse === "*" || ssid === targetSSID) {
                        const signalInt = parseInt(signalStr) || 0;
                        const newLevel = root.signalPercentToLevel(signalInt);

                        if (root.activeSignal !== newLevel) {
                            root.activeSignal = newLevel;
                        }

                        // Update the network in our map too
                        if (root.networks[ssid]) {
                            let nets = Object.assign({}, root.networks);
                            nets[ssid] = Object.assign({}, nets[ssid]);
                            nets[ssid].strength = signalInt;
                            nets[ssid].signal = newLevel;
                            root.networks = nets;
                        }
                        break;
                    }
                }
            }
        }
    }

    // ========================================
    // Process: Profile Check
    // ========================================
    Process {
        id: profileCheckProcess
        running: false
        command: ["nmcli", "-t", "-f", "NAME", "connection", "show"]

        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                if (root.ignoreScanResults) {
                    root.scanning = false;
                    if (root.scanPending) {
                        root.scanPending = false;
                        root.delayedScan(100);
                    }
                    return;
                }

                const profiles = {};
                const lines = data.split("\n").filter(l => l.trim());

                for (const line of lines) {
                    profiles[line.trim()] = true;
                }

                root._existingProfiles = profiles;
                scanProcess.running = true;
            }
        }
    }

    // ========================================
    // Process: Network Scan
    // ========================================
    Process {
        id: scanProcess
        running: false
        command: ["nmcli", "-t", "-f", "SSID,SECURITY,SIGNAL,IN-USE", "device", "wifi", "list", "--rescan", "yes"]

        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                if (root.ignoreScanResults) {
                    root.scanning = false;
                    if (root.scanPending) {
                        root.scanPending = false;
                        root.delayedScan(100);
                    }
                    return;
                }

                const lines = data.split("\n");
                const networksMap = {};

                // Use our confirmed connection state, not what the scan says
                const connectedSSID = root._confirmedSSID || root.activeConnection;

                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim();
                    if (!line)
                        continue;

                    // Parse from end: SSID:SECURITY:SIGNAL:IN-USE
                    const lastColonIdx = line.lastIndexOf(":");
                    if (lastColonIdx === -1)
                        continue;
                    const inUse = line.substring(lastColonIdx + 1);
                    const remaining1 = line.substring(0, lastColonIdx);

                    const secondLastColonIdx = remaining1.lastIndexOf(":");
                    if (secondLastColonIdx === -1)
                        continue;
                    const signal = remaining1.substring(secondLastColonIdx + 1);
                    const remaining2 = remaining1.substring(0, secondLastColonIdx);

                    const thirdLastColonIdx = remaining2.lastIndexOf(":");
                    if (thirdLastColonIdx === -1)
                        continue;
                    const security = remaining2.substring(thirdLastColonIdx + 1);
                    const ssid = remaining2.substring(0, thirdLastColonIdx);

                    if (!ssid)
                        continue;

                    const signalInt = parseInt(signal) || 0;
                    // Use our sticky confirmed state, not the scan's IN-USE marker
                    const isConnected = ssid === connectedSSID;
                    const secured = root.isSecured(security);

                    if (!networksMap[ssid]) {
                        networksMap[ssid] = {
                            ssid: ssid,
                            security: security || "--",
                            strength: signalInt,
                            signal: root.signalPercentToLevel(signalInt),
                            secured: secured,
                            connected: isConnected,
                            existing: ssid in root._existingProfiles
                        };
                    } else {
                        const existing = networksMap[ssid];
                        if (signalInt > existing.strength) {
                            existing.strength = signalInt;
                            existing.signal = root.signalPercentToLevel(signalInt);
                            existing.security = security || "--";
                        }
                        // Always use our sticky connected state
                        if (isConnected) {
                            existing.connected = true;
                        }
                    }

                    // Update active signal if this is connected network
                    if (isConnected && networksMap[ssid]) {
                        root.activeSignal = networksMap[ssid].signal;
                    }
                }

                // Ensure connected network is always in the list
                if (connectedSSID && !networksMap[connectedSSID]) {
                    networksMap[connectedSSID] = {
                        ssid: connectedSSID,
                        security: "--",
                        strength: 100,
                        signal: root.activeSignal || 4,
                        secured: true,
                        connected: true,
                        existing: true
                    };
                }

                root.networks = networksMap;
                root.scanning = false;

                console.log("[WiFi] Scan complete:", Object.keys(networksMap).length, "networks");

                if (root.scanPending) {
                    root.scanPending = false;
                    root.delayedScan(100);
                }
            }
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                root.scanning = false;
                console.error("[WiFi] Scan failed");
                root.delayedScan(5000);
            }
        }
    }

    // ========================================
    // Process: Connect
    // ========================================
    Process {
        id: connectProcess
        property string ssid: ""
        property string password: ""
        property bool useExisting: false
        running: false

        command: {
            if (useExisting) {
                return ["nmcli", "connection", "up", "id", ssid];
            } else {
                const cmd = ["nmcli", "device", "wifi", "connect", ssid];
                if (password) {
                    cmd.push("password", password);
                }
                return cmd;
            }
        }

        environment: ({
                "LC_ALL": "C"
            })

        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                const output = data.trim();

                if (output && (output.includes("successfully activated") || output.includes("Connection successfully"))) {
                    console.log("[WiFi] Connected to", connectProcess.ssid);
                    root._setConnected(connectProcess.ssid);
                    root.connecting = false;
                    root.connectingTo = "";
                    root.delayedScan(3000);
                }
            }
        }

        stderr: SplitParser {
            splitMarker: ""
            onRead: data => {
                root.connecting = false;
                root.connectingTo = "";

                if (data.trim()) {
                    if (data.includes("Secrets were required") || data.includes("no secrets provided")) {
                        root.lastError = "Incorrect password";
                        Qt.callLater(() => root.forget(connectProcess.ssid));
                    } else if (data.includes("No network with SSID")) {
                        root.lastError = "Network not found";
                    } else if (data.includes("Timeout")) {
                        root.lastError = "Connection timeout";
                    } else {
                        root.lastError = data.split("\n")[0].trim();
                    }
                    console.error("[WiFi] Connect failed:", root.lastError);
                }
            }
        }
    }

    // ========================================
    // Process: Disconnect
    // ========================================
    Process {
        id: disconnectProcess
        property string ssid: ""
        running: false
        command: ["nmcli", "connection", "down", "id", ssid]

        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                console.log("[WiFi] Disconnected from", disconnectProcess.ssid);
                root._setDisconnected();
                root.disconnectingFrom = "";
                root.delayedScan(1000);
            }
        }

        stderr: SplitParser {
            splitMarker: ""
            onRead: data => {
                root.disconnectingFrom = "";
                if (data.trim()) {
                    console.error("[WiFi] Disconnect error:", data);
                }
                root.delayedScan(3000);
            }
        }
    }

    // ========================================
    // Process: Forget Network
    // ========================================
    Process {
        id: forgetProcess
        property string ssid: ""
        running: false

        command: ["sh", "-c", `
            ssid="$1"
            deleted=false

            if nmcli connection delete id "$ssid" 2>/dev/null; then
                echo "Deleted: $ssid"
                deleted=true
            fi

            if nmcli connection delete id "Auto $ssid" 2>/dev/null; then
                echo "Deleted: Auto $ssid"
                deleted=true
            fi

            for i in 1 2 3 4 5; do
                if nmcli connection delete id "$ssid $i" 2>/dev/null; then
                    echo "Deleted: $ssid $i"
                    deleted=true
                fi
            done

            if [ "$deleted" = "false" ]; then
                echo "No profiles found for: $ssid" >&2
                exit 1
            fi
        `, "--", ssid]

        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                console.log("[WiFi] Forgot network:", forgetProcess.ssid);

                let nets = Object.assign({}, root.networks);
                if (nets[forgetProcess.ssid]) {
                    nets[forgetProcess.ssid] = Object.assign({}, nets[forgetProcess.ssid]);
                    nets[forgetProcess.ssid].existing = false;
                    root.networks = nets;
                }

                root.forgettingNetwork = "";
                root.delayedScan(2000);
            }
        }

        stderr: SplitParser {
            splitMarker: ""
            onRead: data => {
                root.forgettingNetwork = "";
                if (data.trim() && !data.includes("No profiles found")) {
                    console.error("[WiFi] Forget error:", data);
                }
                root.delayedScan(3000);
            }
        }
    }
}
