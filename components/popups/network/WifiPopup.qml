import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../../service" as Service
import "../../theme"
import "../../ui" as UI

// Material 3 WiFi Networks Popup - Bar-connected style
UI.PanelPopupBase {
    id: wifiPopup

    popupWidth: 360
    popupHeight: 480

    // Track which network shows forget confirmation
    property string expandedSsid: ""

    // Reference to the password dialog (set by parent)
    property var passwordDialog: null

    // Computed network lists
    readonly property var knownNetworks: {
        if (!Service.WiFiService.wifiEnabled)
            return [];

        const nets = Object.values(Service.WiFiService.networks);
        const known = nets.filter(n => n.connected || n.existing);
        known.sort((a, b) => {
            if (a.connected !== b.connected)
                return b.connected - a.connected;
            return b.strength - a.strength;
        });
        return known;
    }

    readonly property var availableNetworks: {
        if (!Service.WiFiService.wifiEnabled)
            return [];

        const nets = Object.values(Service.WiFiService.networks);
        const available = nets.filter(n => !n.connected && !n.existing);
        available.sort((a, b) => b.strength - a.strength);
        return available;
    }

    onOpened: {
        Service.WiFiService.popupVisible = true;
        expandedSsid = "";
        Service.WiFiService.scan();
    }
    onClosed: {
        Service.WiFiService.popupVisible = false;
    }

    // Handle password dialog submission
    function onPasswordSubmitted(password) {
        if (passwordDialog && passwordDialog.ssid) {
            Service.WiFiService.connect(passwordDialog.ssid, password);
        }
    }

    // Open password dialog for a network
    function requestPassword(ssid) {
        if (passwordDialog) {
            passwordDialog.open(ssid, wifiPopup.screen);
        }
    }

    content: ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ========================================
        // Header
        // ========================================
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            color: "transparent"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 12

                // WiFi Icon
                Text {
                    text: Service.WiFiService.wifiEnabled ? "wifi" : "wifi_off"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 24
                    color: Service.WiFiService.wifiEnabled ? M3Theme.m3Primary : M3Theme.m3OnSurfaceVariant
                }

                // Title
                Text {
                    text: "Wi-Fi"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 20
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurface
                    Layout.fillWidth: true
                }

                // Refresh button
                UI.IconButton {
                    id: refreshBtn
                    icon: "refresh"
                    variant: "standard"
                    size: "small"
                    tooltip: "Scan for networks"
                    enabled: Service.WiFiService.wifiEnabled && !Service.WiFiService.scanning

                    RotationAnimation {
                        target: refreshBtn
                        from: 0
                        to: 360
                        duration: 800
                        loops: Animation.Infinite
                        running: Service.WiFiService.scanning
                        onRunningChanged: {
                            if (!running)
                                refreshBtn.rotation = 0;
                        }
                    }

                    onClicked: Service.WiFiService.scan()
                }

                // WiFi Toggle
                UI.Switch {
                    checked: Service.WiFiService.wifiEnabled
                    onToggled: Service.WiFiService.toggleWifi()
                }
            }
        }

        UI.Divider {
            Layout.fillWidth: true
        }

        // ========================================
        // Error Message
        // ========================================
        Rectangle {
            visible: Service.WiFiService.lastError !== ""
            Layout.fillWidth: true
            Layout.preferredHeight: visible ? errorRow.implicitHeight + 16 : 0
            Layout.margins: 12
            color: Qt.alpha(M3Theme.m3Error, 0.1)
            radius: 12
            border.width: 1
            border.color: M3Theme.m3Error

            RowLayout {
                id: errorRow
                anchors.fill: parent
                anchors.margins: 8
                spacing: 8

                Text {
                    text: "error"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 20
                    color: M3Theme.m3Error
                }

                Text {
                    text: Service.WiFiService.lastError
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 13
                    color: M3Theme.m3Error
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }

                UI.IconButton {
                    icon: "close"
                    size: "small"
                    variant: "standard"
                    onClicked: Service.WiFiService.lastError = ""
                }
            }
        }

        // ========================================
        // WiFi Disabled State
        // ========================================
        Item {
            visible: !Service.WiFiService.wifiEnabled
            Layout.fillWidth: true
            Layout.fillHeight: true

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 16

                Text {
                    text: "wifi_off"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 64
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: "WiFi is disabled"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurface
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: "Turn on WiFi to see available networks"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 13
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        // ========================================
        // Scanning State (when no networks yet)
        // ========================================
        Item {
            visible: Service.WiFiService.wifiEnabled && Service.WiFiService.scanning && Object.keys(Service.WiFiService.networks).length === 0
            Layout.fillWidth: true
            Layout.fillHeight: true

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 16

                UI.CircularProgress {
                    size: 40
                    indeterminate: true
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: "Scanning for networks..."
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        // ========================================
        // Empty State
        // ========================================
        Item {
            visible: Service.WiFiService.wifiEnabled && !Service.WiFiService.scanning && Object.keys(Service.WiFiService.networks).length === 0
            Layout.fillWidth: true
            Layout.fillHeight: true

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 16

                Text {
                    text: "wifi_find"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 64
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: "No networks found"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurface
                    Layout.alignment: Qt.AlignHCenter
                }

                UI.Button {
                    text: "Scan again"
                    icon: "refresh"
                    variant: "tonal"
                    Layout.alignment: Qt.AlignHCenter
                    onClicked: Service.WiFiService.scan()
                }
            }
        }

        // ========================================
        // Networks List
        // ========================================
        Flickable {
            visible: Service.WiFiService.wifiEnabled && Object.keys(Service.WiFiService.networks).length > 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 12
            contentHeight: networksColumn.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: networksColumn
                width: parent.width
                spacing: 8

                // Known Networks Section
                Text {
                    visible: wifiPopup.knownNetworks.length > 0
                    text: "Saved Networks"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: M3Theme.m3Primary
                    Layout.leftMargin: 4
                }

                Repeater {
                    model: wifiPopup.knownNetworks
                    delegate: networkDelegate
                }

                // Spacer between sections
                Item {
                    visible: wifiPopup.knownNetworks.length > 0 && wifiPopup.availableNetworks.length > 0
                    Layout.preferredHeight: 8
                }

                // Available Networks Section
                Text {
                    visible: wifiPopup.availableNetworks.length > 0
                    text: "Available Networks"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: M3Theme.m3Primary
                    Layout.leftMargin: 4
                }

                Repeater {
                    model: wifiPopup.availableNetworks
                    delegate: networkDelegate
                }
            }
        }

        // ========================================
        // Footer
        // ========================================
        UI.Divider {
            Layout.fillWidth: true
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 48
            color: settingsMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
            radius: 0

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animFast
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 12

                Text {
                    text: "settings"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 20
                    color: M3Theme.m3OnSurfaceVariant
                }

                Text {
                    text: "Network Settings"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.fillWidth: true
                }

                Text {
                    text: "open_in_new"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 18
                    color: M3Theme.m3OnSurfaceVariant
                }
            }

            MouseArea {
                id: settingsMA
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    Qt.openUrlExternally("nm-connection-editor");
                    wifiPopup.close();
                }
            }
        }
    }

    // ========================================
    // Network Item Delegate
    // ========================================
    Component {
        id: networkDelegate

        Rectangle {
            id: networkItem

            required property var modelData

            readonly property bool isConnected: modelData.ssid === Service.WiFiService._confirmedSSID || modelData.ssid === Service.WiFiService.activeConnection
            readonly property bool isConnecting: Service.WiFiService.connecting && Service.WiFiService.connectingTo === modelData.ssid
            readonly property bool isDisconnecting: Service.WiFiService.disconnectingFrom === modelData.ssid
            readonly property bool isForgetting: Service.WiFiService.forgettingNetwork === modelData.ssid
            readonly property bool isBusy: isConnecting || isDisconnecting || isForgetting
            readonly property bool showForgetConfirm: wifiPopup.expandedSsid === modelData.ssid

            Layout.fillWidth: true
            implicitHeight: contentColumn.implicitHeight + 16
            radius: 16
            color: {
                if (isConnected)
                    return Qt.alpha(M3Theme.m3Primary, 0.12);
                if (networkMA.containsMouse)
                    return M3Theme.m3SurfaceContainerHighest;
                return M3Theme.m3SurfaceContainer;
            }
            border.width: isConnected ? 1 : 0
            border.color: isConnected ? M3Theme.m3Primary : "transparent"
            opacity: isBusy ? 0.7 : 1.0

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animFast
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: M3Theme.animFast
                }
            }

            MouseArea {
                id: networkMA
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (networkItem.isBusy)
                        return;
                    if (networkItem.showForgetConfirm)
                        return;

                    if (networkItem.isConnected) {
                        Service.WiFiService.disconnect(networkItem.modelData.ssid);
                    } else if (networkItem.modelData.existing || !networkItem.modelData.secured) {
                        Service.WiFiService.connect(networkItem.modelData.ssid, "");
                    } else {
                        // Open password dialog
                        wifiPopup.requestPassword(networkItem.modelData.ssid);
                    }
                }
            }

            ColumnLayout {
                id: contentColumn
                anchors.fill: parent
                anchors.margins: 8
                spacing: 8

                // Main network row
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    // Signal strength icon
                    Text {
                        text: Service.WiFiService.signalLevelToIcon(networkItem.modelData.signal)
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: networkItem.isConnected ? M3Theme.m3Primary : M3Theme.m3OnSurfaceVariant
                    }

                    // Network info
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: networkItem.modelData.ssid
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: networkItem.isConnected ? Font.Medium : Font.Normal
                            color: networkItem.isConnected ? M3Theme.m3Primary : M3Theme.m3OnSurface
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        RowLayout {
                            spacing: 6

                            // Status text
                            Text {
                                text: {
                                    if (networkItem.isConnecting)
                                        return "Connecting...";
                                    if (networkItem.isDisconnecting)
                                        return "Disconnecting...";
                                    if (networkItem.isForgetting)
                                        return "Forgetting...";
                                    if (networkItem.isConnected)
                                        return "Connected";
                                    if (networkItem.modelData.existing)
                                        return "Saved";
                                    return networkItem.modelData.secured ? "Secured" : "Open";
                                }
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 12
                                color: {
                                    if (networkItem.isConnected)
                                        return M3Theme.m3Primary;
                                    if (networkItem.isConnecting)
                                        return M3Theme.m3Tertiary;
                                    return M3Theme.m3OnSurfaceVariant;
                                }
                            }

                            // Signal strength
                            Text {
                                text: "• " + networkItem.modelData.strength + "%"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 12
                                color: M3Theme.m3OnSurfaceVariant
                            }
                        }
                    }

                    // Busy indicator
                    UI.CircularProgress {
                        visible: networkItem.isBusy
                        size: 24
                        indeterminate: true
                    }

                    // Lock icon for secured networks
                    Text {
                        visible: networkItem.modelData.secured && !networkItem.isConnected && !networkItem.isBusy
                        text: "lock"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 18
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    // Connected checkmark
                    Text {
                        visible: networkItem.isConnected && !networkItem.isBusy
                        text: "check_circle"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 22
                        color: M3Theme.m3Primary
                    }

                    // Forget button (for saved networks)
                    UI.IconButton {
                        visible: networkItem.modelData.existing && !networkItem.isConnected && !networkItem.isBusy && !networkItem.showForgetConfirm
                        icon: "delete"
                        size: "small"
                        variant: "standard"
                        tooltip: "Forget network"
                        onClicked: {
                            wifiPopup.expandedSsid = networkItem.modelData.ssid;
                        }
                    }
                }

                // Forget confirmation row
                Rectangle {
                    visible: networkItem.showForgetConfirm
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    color: Qt.alpha(M3Theme.m3Error, 0.1)
                    radius: 12

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 8

                        Text {
                            text: "delete"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: M3Theme.m3Error
                        }

                        Text {
                            text: "Forget this network?"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 13
                            color: M3Theme.m3Error
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            Layout.preferredWidth: forgetBtnText.implicitWidth + 16
                            Layout.preferredHeight: 28
                            radius: 14
                            color: forgetBtnMA.containsMouse ? Qt.alpha(M3Theme.m3Error, 0.1) : "transparent"

                            Text {
                                id: forgetBtnText
                                anchors.centerIn: parent
                                text: "Forget"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: M3Theme.m3Error
                            }

                            MouseArea {
                                id: forgetBtnMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Service.WiFiService.forget(networkItem.modelData.ssid);
                                    wifiPopup.expandedSsid = "";
                                }
                            }
                        }

                        UI.IconButton {
                            icon: "close"
                            size: "small"
                            variant: "standard"
                            onClicked: wifiPopup.expandedSsid = ""
                        }
                    }
                }
            }
        }
    }
}
