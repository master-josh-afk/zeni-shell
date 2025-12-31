import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../../service" as Service
import "../../theme"
import "../../ui" as UI

// Material 3 Bluetooth Devices Popup Window - Bar-connected style
UI.PanelPopupBase {
    id: bluetoothPopup

    // Popup configuration
    popupWidth: 340
    popupHeight: 420

    // Use device lists from service (which uses adapter.devices)
    // Use allDevices from service directly to avoid .values resolution issues
    readonly property var allDevices: Service.BluetoothService.allDevices
    readonly property var connectedDevices: Service.BluetoothService.connectedDevices
    readonly property var pairedNotConnectedDevices: Service.BluetoothService.pairedDevices.filter(d => !d.connected)
    readonly property var availableDevices: Service.BluetoothService.availableDevices
    readonly property bool hasAnyDevices: allDevices.length > 0

    // Update visibility state for smart polling
    onOpened: {
        Service.BluetoothService.bluetoothPopupVisible = true;
        if (Service.BluetoothService.enabled) {
            Service.BluetoothService.startDiscovery();
        }
    }
    onClosed: {
        Service.BluetoothService.bluetoothPopupVisible = false;
    }

    // Popup content
    content: ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // Header
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Text {
                text: "bluetooth"
                font.family: "Material Symbols Outlined"
                font.pixelSize: 24
                color: Service.BluetoothService.enabled ? M3Theme.m3Primary : M3Theme.m3OnSurfaceVariant
            }

            Text {
                text: "Bluetooth"
                font.family: M3Theme.fontFamily
                font.pixelSize: 18
                font.weight: Font.Medium
                color: M3Theme.m3OnSurface
                Layout.fillWidth: true
            }

            // Scan/Discovery button
            UI.IconButton {
                id: scanBtn
                icon: Service.BluetoothService.discovering ? "stop" : "refresh"
                variant: "standard"
                size: "small"
                tooltip: Service.BluetoothService.discovering ? "Stop scanning" : "Scan for devices"
                enabled: Service.BluetoothService.enabled

                // Rotation animation when discovering
                RotationAnimation {
                    id: scanSpin
                    target: scanBtn
                    from: 0
                    to: 360
                    duration: 800
                    loops: Animation.Infinite
                    running: Service.BluetoothService.discovering && scanBtn.icon === "refresh"
                    onRunningChanged: if (!running)
                        scanBtn.rotation = 0
                }

                onClicked: Service.BluetoothService.toggleDiscovery()
            }

            // Bluetooth Toggle
            UI.Switch {
                checked: Service.BluetoothService.enabled
                onToggled: Service.BluetoothService.toggleBluetooth()
            }
        }

        // Divider
        UI.Divider {
            Layout.fillWidth: true
            Layout.topMargin: 8
            Layout.bottomMargin: 8
        }

        // Disabled state placeholder
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !Service.BluetoothService.enabled

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 16

                Text {
                    text: "bluetooth_disabled"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 48
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: "Bluetooth is disabled"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: "Turn on Bluetooth to see\navailable devices"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 13
                    color: M3Theme.m3OnSurfaceVariant
                    opacity: 0.7
                    horizontalAlignment: Text.AlignHCenter
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        // Loading indicator when scanning with no devices
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: Service.BluetoothService.enabled && Service.BluetoothService.discovering && !bluetoothPopup.hasAnyDevices

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 12

                UI.CircularProgress {
                    size: 32
                    indeterminate: true
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: "Scanning for devices..."
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 13
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        // Devices List
        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: devicesList.implicitHeight
            clip: true
            visible: Service.BluetoothService.enabled

            ColumnLayout {
                id: devicesList
                width: parent.width
                spacing: 4

                // All devices in a single list
                Repeater {
                    id: devicesRepeater
                    property var deviceList: Service.BluetoothService.sortDevices(bluetoothPopup.allDevices)
                    model: deviceList.length
                    delegate: BluetoothDeviceDelegate {
                        required property int index
                        property var btDevice: devicesRepeater.deviceList[index]
                        device: btDevice
                        isConnected: btDevice?.connected === true
                        isPaired: btDevice?.paired === true || btDevice?.trusted === true
                    }
                }

                // Scanning indicator at bottom
                RowLayout {
                    visible: Service.BluetoothService.discovering && bluetoothPopup.hasAnyDevices
                    Layout.fillWidth: true
                    Layout.topMargin: 12
                    spacing: 8

                    UI.CircularProgress {
                        size: 16
                        indeterminate: true
                    }

                    Text {
                        text: "Scanning..."
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }

                // Empty state when no devices
                Text {
                    visible: Service.BluetoothService.enabled && !Service.BluetoothService.discovering && !bluetoothPopup.hasAnyDevices
                    text: "No devices found\nTap refresh to scan"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.fillWidth: true
                    Layout.topMargin: 20
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }

        // Divider
        UI.Divider {
            Layout.fillWidth: true
            Layout.topMargin: 8
            Layout.bottomMargin: 4
        }

        // Footer - Bluetooth Settings
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 48
            radius: 12
            color: settingsMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animNormal
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                Text {
                    text: "settings"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 20
                    color: M3Theme.m3OnSurfaceVariant
                }

                Text {
                    text: "Bluetooth settings"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.fillWidth: true
                }

                Text {
                    text: "arrow_forward"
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
                onClicked: Qt.openUrlExternally("blueman-manager")
            }
        }
    }

    // ========================================
    // Device Delegate Component
    // ========================================
    component BluetoothDeviceDelegate: Rectangle {
        id: deviceDelegate

        required property var device
        property bool isConnected: false
        property bool isPaired: false

        readonly property bool isBusy: Service.BluetoothService.isDeviceBusy(deviceDelegate.device)
        readonly property string deviceName: Service.BluetoothService.getDeviceName(deviceDelegate.device)
        readonly property string deviceIcon: Service.BluetoothService.getDeviceIcon(deviceDelegate.device)
        readonly property string statusText: Service.BluetoothService.getStatusString(deviceDelegate.device)
        readonly property int batteryLevel: Service.BluetoothService.getBatteryLevel(deviceDelegate.device)

        Layout.fillWidth: true
        implicitHeight: 60
        radius: 16
        color: deviceMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : (deviceDelegate.isConnected ? M3Theme.m3SecondaryContainer : "transparent")

        Behavior on color {
            ColorAnimation {
                duration: M3Theme.animNormal
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            spacing: 12

            // Device Icon
            Text {
                text: deviceDelegate.deviceIcon
                font.family: "Material Symbols Outlined"
                font.pixelSize: 24
                color: deviceDelegate.isConnected ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant
            }

            // Device Info
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: deviceDelegate.deviceName
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: deviceDelegate.isConnected ? Font.Medium : Font.Normal
                    color: deviceDelegate.isConnected ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                RowLayout {
                    spacing: 8
                    visible: deviceDelegate.statusText !== "" || deviceDelegate.batteryLevel >= 0

                    Text {
                        visible: deviceDelegate.statusText !== ""
                        text: deviceDelegate.statusText
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: {
                            if (deviceDelegate.isBusy)
                                return M3Theme.m3Primary;
                            if (deviceDelegate.isConnected)
                                return M3Theme.m3OnSecondaryContainer;
                            return M3Theme.m3OnSurfaceVariant;
                        }
                        opacity: 0.8
                    }

                    // Battery indicator
                    RowLayout {
                        visible: deviceDelegate.batteryLevel >= 0
                        spacing: 4

                        Text {
                            text: Service.BluetoothService.getBatteryIcon(deviceDelegate.device)
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 14
                            color: deviceDelegate.batteryLevel <= 20 ? M3Theme.m3Error : M3Theme.m3OnSurfaceVariant
                        }

                        Text {
                            text: deviceDelegate.batteryLevel + "%"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            color: deviceDelegate.batteryLevel <= 20 ? M3Theme.m3Error : M3Theme.m3OnSurfaceVariant
                        }
                    }
                }
            }

            // Busy indicator
            UI.CircularProgress {
                visible: deviceDelegate.isBusy
                size: 20
                indeterminate: true
            }

            // Connect/Disconnect button
            UI.Button {
                visible: !deviceDelegate.isBusy
                text: deviceDelegate.isConnected ? "Disconnect" : "Connect"
                variant: deviceDelegate.isConnected ? "outlined" : "filled"
                size: "small"
                onClicked: {
                    if (deviceDelegate.isConnected) {
                        Service.BluetoothService.disconnectDevice(deviceDelegate.device);
                    } else {
                        Service.BluetoothService.connectDevice(deviceDelegate.device);
                    }
                }
            }
        }

        MouseArea {
            id: deviceMA
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.RightButton
            cursorShape: Qt.PointingHandCursor

            // Right-click to forget
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton && deviceDelegate.isPaired) {
                    Service.BluetoothService.forgetDevice(deviceDelegate.device);
                }
            }
        }

        // Tooltip for right-click hint
        ToolTip {
            visible: deviceMA.containsMouse && deviceDelegate.isPaired
            text: "Right-click to forget device"
            delay: 1000
        }
    }
}
