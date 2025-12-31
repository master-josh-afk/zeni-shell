import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../theme"
import "../../ui" as UI
import "../../../service" as Service

// Display Settings Tab - Monitors, Brightness, Night Light
ColumnLayout {
    id: root
    spacing: 16

    // ========================================
    // Connected Displays (FIRST)
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: monitorsContent.implicitHeight + 40
        radius: 16
        color: M3Theme.m3SurfaceContainer

        ColumnLayout {
            id: monitorsContent
            anchors.fill: parent
            anchors.margins: 20
            spacing: 12

            RowLayout {
                spacing: 8
                Text {
                    text: "desktop_windows"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 18
                    color: M3Theme.m3Primary
                }
                Text {
                    text: "Connected Displays"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: M3Theme.m3OnSurface
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: (Quickshell.screens ? Quickshell.screens.length : 0) + " display" + ((Quickshell.screens && Quickshell.screens.length !== 1) ? "s" : "")
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 12
                    color: M3Theme.m3OnSurfaceVariant
                }
            }

            // Display list
            Column {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: Quickshell.screens || []

                    Rectangle {
                        width: parent.width
                        height: 56
                        radius: 12
                        color: M3Theme.m3SurfaceContainerHigh

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 12

                            Rectangle {
                                Layout.preferredWidth: 36
                                Layout.preferredHeight: 36
                                radius: 8
                                color: index === 0 ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainerHighest

                                Text {
                                    anchors.centerIn: parent
                                    text: "monitor"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 18
                                    color: index === 0 ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                                }
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 2

                                Row {
                                    spacing: 8
                                    Text {
                                        text: modelData.name || "Display " + (index + 1)
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 13
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnSurface
                                    }
                                    Rectangle {
                                        visible: index === 0
                                        width: pLabel.implicitWidth + 10
                                        height: 18
                                        radius: 9
                                        color: M3Theme.m3TertiaryContainer

                                        Text {
                                            id: pLabel
                                            anchors.centerIn: parent
                                            text: "Primary"
                                            font.family: M3Theme.fontFamily
                                            font.pixelSize: 9
                                            font.weight: Font.Medium
                                            color: M3Theme.m3OnTertiaryContainer
                                        }
                                    }
                                }

                                Text {
                                    text: (modelData.width || 0) + " × " + (modelData.height || 0)
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 11
                                    color: M3Theme.m3OnSurfaceVariant
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ========================================
    // Brightness Control
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: brightnessContent.implicitHeight + 40
        radius: 16
        color: M3Theme.m3SurfaceContainer

        ColumnLayout {
            id: brightnessContent
            anchors.fill: parent
            anchors.margins: 20
            spacing: 16

            RowLayout {
                spacing: 8
                Text {
                    text: "brightness_high"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 18
                    color: M3Theme.m3Primary
                }
                Text {
                    text: "Brightness"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: M3Theme.m3OnSurface
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: Service.BrightnessService.brightness + "%"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.Medium
                    color: M3Theme.m3Primary
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "brightness_low"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 18
                    color: M3Theme.m3OnSurfaceVariant
                }

                UI.Slider {
                    id: brightnessSlider
                    Layout.fillWidth: true
                    from: 1
                    to: 100
                    value: Service.BrightnessService.brightness
                    stepSize: 1
                    onMoved: function(val) {
                        Service.BrightnessService.setBrightness(val);
                    }
                }

                Text {
                    text: "brightness_high"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 18
                    color: M3Theme.m3OnSurfaceVariant
                }
            }

            Text {
                text: Service.BrightnessService.device ? "Device: " + Service.BrightnessService.device : "No backlight device found"
                font.family: M3Theme.fontFamily
                font.pixelSize: 11
                color: M3Theme.m3OnSurfaceVariant
                opacity: 0.7
            }
        }
    }

    // ========================================
    // Night Light
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: nightLightContent.implicitHeight + 40
        radius: 16
        color: M3Theme.m3SurfaceContainer

        ColumnLayout {
            id: nightLightContent
            anchors.fill: parent
            anchors.margins: 20
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "nightlight"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 18
                    color: M3Theme.m3Primary
                }

                Column {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        text: "Night Light"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: M3Theme.m3OnSurface
                    }
                    Text {
                        text: "Reduce blue light to help you sleep better"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }

                UI.Switch {
                    checked: Service.SettingsService.nightLightEnabled
                    onToggled: function(checked) {
                        Service.SettingsService.setNightLightEnabled(checked);
                    }
                }
            }

            // Temperature slider (visible when enabled)
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 12
                visible: Service.SettingsService.nightLightEnabled
                opacity: visible ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: 200 } }

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Color Temperature"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        color: M3Theme.m3OnSurfaceVariant
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: Service.SettingsService.nightLightTemp + "K"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: M3Theme.m3Primary
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Text {
                        text: "Warm"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        color: "#FF6B35"
                    }

                    UI.Slider {
                        id: tempSlider
                        Layout.fillWidth: true
                        from: 1000
                        to: 6500
                        value: Service.SettingsService.nightLightTemp
                        stepSize: 100
                        activeTrackColor: "#FFB347"
                        handleColor: "#FFB347"
                        onMoved: function(val) {
                            Service.SettingsService.setNightLightTemp(Math.round(val));
                        }
                    }

                    Text {
                        text: "Cool"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }
            }
        }
    }

    // ========================================
    // System Info
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: infoContent.implicitHeight + 40
        radius: 16
        color: M3Theme.m3SurfaceContainer

        ColumnLayout {
            id: infoContent
            anchors.fill: parent
            anchors.margins: 20
            spacing: 12

            RowLayout {
                spacing: 8
                Text {
                    text: "info"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 18
                    color: M3Theme.m3Primary
                }
                Text {
                    text: "System Info"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: M3Theme.m3OnSurface
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Compositor"; font.family: M3Theme.fontFamily; font.pixelSize: 13; color: M3Theme.m3OnSurfaceVariant; Layout.fillWidth: true }
                Text { text: Service.CompositorService.isNiri ? "Niri" : (Service.CompositorService.isHyprland ? "Hyprland" : "Unknown"); font.family: M3Theme.fontFamily; font.pixelSize: 13; font.weight: Font.Medium; color: M3Theme.m3OnSurface }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: M3Theme.m3OutlineVariant; opacity: 0.3 }

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Session"; font.family: M3Theme.fontFamily; font.pixelSize: 13; color: M3Theme.m3OnSurfaceVariant; Layout.fillWidth: true }
                Text { text: Quickshell.env("XDG_SESSION_TYPE") || "Unknown"; font.family: M3Theme.fontFamily; font.pixelSize: 13; font.weight: Font.Medium; color: M3Theme.m3OnSurface }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: M3Theme.m3OutlineVariant; opacity: 0.3 }

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Desktop"; font.family: M3Theme.fontFamily; font.pixelSize: 13; color: M3Theme.m3OnSurfaceVariant; Layout.fillWidth: true }
                Text { text: Quickshell.env("XDG_CURRENT_DESKTOP") || "Unknown"; font.family: M3Theme.fontFamily; font.pixelSize: 13; font.weight: Font.Medium; color: M3Theme.m3OnSurface }
            }
        }
    }
}
