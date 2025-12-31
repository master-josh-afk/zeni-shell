import QtQuick
import "../../theme"
import "../../../service" as Service

Item {
    id: root

    property bool isOpen: false
    signal clicked

    // Connected device info
    readonly property var connectedDevices: Service.BluetoothService.connectedDevices
    readonly property bool hasConnected: connectedDevices && connectedDevices.length > 0
    readonly property string deviceName: {
        if (hasConnected && connectedDevices[0]) {
            var dev = connectedDevices[0];
            return dev.name || dev.deviceName || "";
        }
        return "";
    }

    // Hover and expansion state
    readonly property bool isHovered: mouseArea.containsMouse
    readonly property bool shouldExpand: isHovered && hasConnected && deviceName !== ""

    implicitWidth: pill.width
    implicitHeight: 32

    Rectangle {
        id: pill
        height: 32
        radius: 16
        anchors.verticalCenter: parent.verticalCenter

        // Width: base 32 + extra for name when expanded
        width: shouldExpand ? (32 + expandedContent.width + 8) : 32

        Behavior on width {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        color: {
            if (root.isOpen)
                return M3Theme.m3SecondaryContainer;
            if (root.isHovered)
                return M3Theme.m3SurfaceContainerHighest;
            if (Service.SettingsService.showWidgetBackground)
                return M3Theme.m3SurfaceContainerHigh;
            return "transparent";
        }

        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }

        border.width: Service.SettingsService.showWidgetBackground ? 1 : 0
        border.color: Service.SettingsService.showWidgetBackground ? M3Theme.m3OutlineVariant : "transparent"

        // Icon - fixed position on left
        Item {
            id: iconContainer
            width: 32
            height: 32
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter

            Text {
                anchors.centerIn: parent
                text: {
                    if (!Service.BluetoothService.enabled)
                        return "bluetooth_disabled";
                    if (root.hasConnected)
                        return "bluetooth_connected";
                    if (Service.BluetoothService.discovering)
                        return "bluetooth_searching";
                    return "bluetooth";
                }
                font.family: "Material Symbols Outlined"
                font.pixelSize: 20
                color: {
                    if (root.isOpen)
                        return M3Theme.m3OnSecondaryContainer;
                    if (root.hasConnected)
                        return M3Theme.m3Primary;
                    return M3Theme.m3OnSurfaceVariant;
                }

                Behavior on color {
                    ColorAnimation {
                        duration: 150
                    }
                }
            }

            // Connected indicator dot
            Rectangle {
                visible: root.hasConnected && !root.shouldExpand
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.rightMargin: 4
                anchors.topMargin: 4
                width: 8
                height: 8
                radius: 4
                color: M3Theme.m3Primary

                Rectangle {
                    anchors.centerIn: parent
                    width: 12
                    height: 12
                    radius: 6
                    color: "transparent"
                    border.width: 2
                    border.color: Service.SettingsService.showWidgetBackground ? M3Theme.m3SurfaceContainerHigh : M3Theme.m3Surface
                    z: -1
                }
            }
        }

        // Expanded content - anchored to right of icon
        Row {
            id: expandedContent
            anchors.left: iconContainer.right
            anchors.leftMargin: -4
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            clip: true

            // Dot separator
            Text {
                text: "•"
                font.pixelSize: 10
                color: M3Theme.m3Primary
                anchors.verticalCenter: parent.verticalCenter
                opacity: root.shouldExpand ? 1 : 0
                visible: opacity > 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 150
                        easing.type: Easing.OutCubic
                    }
                }
            }

            // Device name
            Text {
                id: nameText
                text: root.deviceName
                font.family: M3Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.isOpen ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface
                anchors.verticalCenter: parent.verticalCenter
                opacity: root.shouldExpand ? 1 : 0
                visible: opacity > 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        // Click handler
        MouseArea {
            id: mouseArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }

        // Press scale effect
        scale: mouseArea.pressed ? 0.96 : 1.0
        Behavior on scale {
            NumberAnimation {
                duration: 100
                easing.type: Easing.OutCubic
            }
        }
    }
}
