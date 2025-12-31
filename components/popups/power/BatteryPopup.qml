import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../../../service" as Service
import "../../theme"
import "../../ui" as UI

// Material 3 Battery Popup - Bar-connected style
UI.PanelPopupBase {
    id: batteryPopup

    // Popup configuration
    popupWidth: 320
    popupHeight: 460

    // Popup content
    content: ColumnLayout {
        anchors.fill: parent
        spacing: 16

        // Header
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            // Custom battery icon
            Item {
                implicitWidth: 28
                implicitHeight: 16

                Rectangle {
                    id: headerBatteryBody
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: 24
                    implicitHeight: 14
                    radius: 3
                    color: "transparent"
                    border.width: 2
                    border.color: M3Theme.m3Primary

                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.margins: 2
                        width: Math.max(0, (parent.width - 4) * (Service.BatteryService.percentage / 100))
                        radius: 1.5
                        color: M3Theme.m3Primary
                    }
                }

                Rectangle {
                    anchors.left: headerBatteryBody.right
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: 3
                    implicitHeight: 7
                    radius: 1
                    color: M3Theme.m3Primary
                }

                // Charging pulse animation overlay
                Rectangle {
                    visible: Service.BatteryService.charging
                    anchors.left: headerBatteryBody.left
                    anchors.top: headerBatteryBody.top
                    anchors.bottom: headerBatteryBody.bottom
                    anchors.margins: 2
                    width: Math.max(0, (headerBatteryBody.width - 4) * (Service.BatteryService.percentage / 100))
                    radius: 1.5
                    color: "transparent"

                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: "#ffffff"
                        opacity: 0

                        SequentialAnimation on opacity {
                            running: Service.BatteryService.charging
                            loops: Animation.Infinite
                            NumberAnimation {
                                to: 0.4
                                duration: 800
                                easing.type: Easing.InOutSine
                            }
                            NumberAnimation {
                                to: 0
                                duration: 800
                                easing.type: Easing.InOutSine
                            }
                        }
                    }
                }
            }

            Text {
                text: "Battery"
                font.family: M3Theme.fontFamily
                font.pixelSize: 18
                font.weight: Font.Medium
                color: M3Theme.m3OnSurface
                Layout.fillWidth: true
            }
        }

        // Battery Percentage and Status
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 100
            radius: 20
            color: M3Theme.m3SurfaceContainerHighest

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 4

                Text {
                    text: Service.BatteryService.percentage + "%"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 42
                    font.weight: Font.Bold
                    color: Service.BatteryService.percentage <= 20 ? M3Theme.m3Error : M3Theme.m3Primary
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: Service.BatteryService.status
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        // Details Grid
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 12
            rowSpacing: 12

            // Time Remaining
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 70
                radius: 16
                color: M3Theme.m3SurfaceContainerHigh

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 2

                    Text {
                        text: Service.BatteryService.timeRemainingText
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: Service.BatteryService.charging ? "Until Full" : "Time Left"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                        Layout.alignment: Qt.AlignHCenter
                    }
                }
            }

            // Power Usage
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 70
                radius: 16
                color: M3Theme.m3SurfaceContainerHigh

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 2

                    Text {
                        text: Service.BatteryService.powerText
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "Power"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                        Layout.alignment: Qt.AlignHCenter
                    }
                }
            }
        }

        // Power Profiles
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8
            visible: Service.PowerProfileService.available

            Text {
                text: "Power Mode"
                font.family: M3Theme.fontFamily
                font.pixelSize: 14
                font.weight: Font.Medium
                color: M3Theme.m3OnSurfaceVariant
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: [
                        {
                            label: "Saver",
                            icon: "eco",
                            profile: PowerProfile.PowerSaver
                        },
                        {
                            label: "Balanced",
                            icon: "balance",
                            profile: PowerProfile.Balanced
                        },
                        {
                            label: "Perf",
                            icon: "speed",
                            profile: PowerProfile.Performance
                        }
                    ]

                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 60
                        radius: 16
                        color: Service.PowerProfileService.profile === modelData.profile ? M3Theme.m3Primary : M3Theme.m3SurfaceContainerHigh

                        Behavior on color {
                            ColorAnimation {
                                duration: M3Theme.animNormal
                            }
                        }

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 4

                            Text {
                                text: modelData.icon
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 24
                                color: Service.PowerProfileService.profile === modelData.profile ? M3Theme.m3OnPrimary : M3Theme.m3OnSurface
                                Layout.alignment: Qt.AlignHCenter
                            }

                            Text {
                                text: modelData.label
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 11
                                font.weight: Font.Medium
                                color: Service.PowerProfileService.profile === modelData.profile ? M3Theme.m3OnPrimary : M3Theme.m3OnSurface
                                Layout.alignment: Qt.AlignHCenter
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: Service.PowerProfileService.setProfile(modelData.profile)
                            cursorShape: Qt.PointingHandCursor
                        }
                    }
                }
            }
        }

        // Zenith Performance Mode
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 70
            radius: 16
            color: Service.PowerProfileService.zenithPerformanceMode ? M3Theme.m3Primary : M3Theme.m3SurfaceContainerHigh

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animNormal
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                Text {
                    text: "rocket_launch"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 24
                    color: Service.PowerProfileService.zenithPerformanceMode ? M3Theme.m3OnPrimary : M3Theme.m3OnSurface
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        text: "Zenith Mode"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        color: Service.PowerProfileService.zenithPerformanceMode ? M3Theme.m3OnPrimary : M3Theme.m3OnSurface
                        Layout.fillWidth: true
                    }

                    Text {
                        text: "Max performance"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        color: Service.PowerProfileService.zenithPerformanceMode ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                        opacity: 0.8
                        Layout.fillWidth: true
                    }
                }

                // Toggle Switch
                Rectangle {
                    implicitWidth: 52
                    implicitHeight: 32
                    radius: 16
                    color: Service.PowerProfileService.zenithPerformanceMode ? M3Theme.m3OnPrimary : M3Theme.m3SurfaceVariant

                    Behavior on color {
                        ColorAnimation {
                            duration: M3Theme.animNormal
                        }
                    }

                    Rectangle {
                        implicitWidth: 24
                        implicitHeight: 24
                        radius: 12
                        x: Service.PowerProfileService.zenithPerformanceMode ? parent.width - width - 4 : 4
                        anchors.verticalCenter: parent.verticalCenter
                        color: Service.PowerProfileService.zenithPerformanceMode ? M3Theme.m3Primary : M3Theme.m3Outline

                        Behavior on x {
                            NumberAnimation {
                                duration: M3Theme.animMedium
                                easing.type: Easing.OutCubic
                            }
                        }

                        Behavior on color {
                            ColorAnimation {
                                duration: M3Theme.animNormal
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Service.PowerProfileService.toggleZenithPerformance()
                    }
                }
            }
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
