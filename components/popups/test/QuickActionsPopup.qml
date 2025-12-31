import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.UPower

import "../../theme"
import "../../../service" as Service

// Quick Actions Popup - Slides up from bottom
PanelWindow {
    id: popup

    property bool isOpen: false
    property var barWindow: null
    property var anchorItem: null

    visible: isOpen || closeAnimation.running

    anchors {
        bottom: true
        left: true
        right: true
    }

    implicitHeight: 380
    margins {
        left: 8
        right: 8
        bottom: 0
    }

    color: "transparent"

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay

    function open() {
        isOpen = true;
    }

    function close() {
        closeAnimation.start();
    }

    function toggle() {
        if (isOpen) close();
        else open();
    }

    // Screenshot process
    Process {
        id: screenshotProcess
        command: ["grimblast", "copy", "area"]
    }

    // Color picker process
    Process {
        id: colorPickerProcess
        command: ["hyprpicker", "-a"]
    }

    // Close animation
    SequentialAnimation {
        id: closeAnimation

        ParallelAnimation {
            NumberAnimation {
                target: panel
                property: "opacity"
                to: 0
                duration: M3Theme.animMedium
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                target: panelTranslate
                property: "y"
                to: panel.height
                duration: M3Theme.animMedium
                easing.type: Easing.InCubic
            }
        }

        ScriptAction {
            script: popup.isOpen = false
        }
    }

    // Click outside to close
    MouseArea {
        anchors.fill: parent
        onClicked: popup.close()
    }

    // Main panel
    Rectangle {
        id: panel
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: 480
        height: 360

        color: M3Theme.m3SurfaceContainer
        radius: 24
        border.color: M3Theme.m3OutlineVariant
        border.width: 1

        transform: Translate {
            id: panelTranslate
            y: popup.isOpen && !closeAnimation.running ? 0 : panel.height

            Behavior on y {
                enabled: !closeAnimation.running
                NumberAnimation {
                    duration: M3Theme.animVerySlow
                    easing.type: Easing.OutCubic
                }
            }
        }

        opacity: popup.isOpen && !closeAnimation.running ? 1 : 0

        Behavior on opacity {
            enabled: !closeAnimation.running
            NumberAnimation {
                duration: M3Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }

        // Square bottom corners
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            width: parent.radius
            height: parent.radius
            color: parent.color
        }
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            width: parent.radius
            height: parent.radius
            color: parent.color
        }
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 1
            color: M3Theme.m3OutlineVariant
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 16

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Quick Actions"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 20
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurface
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: 32
                    height: 32
                    radius: 16
                    color: closeMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: closeMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: popup.close()
                    }
                }
            }

            // Brightness Slider
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "brightness_medium"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 22
                    color: M3Theme.m3Primary
                }

                Slider {
                    id: brightnessSlider
                    Layout.fillWidth: true
                    from: 1
                    to: 100
                    value: Service.BrightnessService.brightness
                    onMoved: Service.BrightnessService.setBrightness(value)

                    background: Rectangle {
                        x: brightnessSlider.leftPadding
                        y: brightnessSlider.topPadding + brightnessSlider.availableHeight / 2 - height / 2
                        width: brightnessSlider.availableWidth
                        height: 6
                        radius: 3
                        color: M3Theme.m3SurfaceContainerHighest

                        Rectangle {
                            width: brightnessSlider.visualPosition * parent.width
                            height: parent.height
                            radius: 3
                            color: M3Theme.m3Primary
                        }
                    }

                    handle: Rectangle {
                        x: brightnessSlider.leftPadding + brightnessSlider.visualPosition * (brightnessSlider.availableWidth - width)
                        y: brightnessSlider.topPadding + brightnessSlider.availableHeight / 2 - height / 2
                        width: 20
                        height: 20
                        radius: 10
                        color: M3Theme.m3Primary
                    }
                }

                Text {
                    text: Math.round(brightnessSlider.value) + "%"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 12
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.preferredWidth: 36
                }
            }

            // Volume Slider
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: Service.VolumeService.muted ? "volume_off" : "volume_up"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 22
                    color: Service.VolumeService.muted ? M3Theme.m3Error : M3Theme.m3Primary

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Service.VolumeService.toggleMute()
                    }
                }

                Slider {
                    id: volumeSlider
                    Layout.fillWidth: true
                    from: 0
                    to: 100
                    value: Service.VolumeService.volume
                    onMoved: Service.VolumeService.setVolume(value)

                    background: Rectangle {
                        x: volumeSlider.leftPadding
                        y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
                        width: volumeSlider.availableWidth
                        height: 6
                        radius: 3
                        color: M3Theme.m3SurfaceContainerHighest

                        Rectangle {
                            width: volumeSlider.visualPosition * parent.width
                            height: parent.height
                            radius: 3
                            color: Service.VolumeService.muted ? M3Theme.m3Error : M3Theme.m3Primary
                        }
                    }

                    handle: Rectangle {
                        x: volumeSlider.leftPadding + volumeSlider.visualPosition * (volumeSlider.availableWidth - width)
                        y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
                        width: 20
                        height: 20
                        radius: 10
                        color: Service.VolumeService.muted ? M3Theme.m3Error : M3Theme.m3Primary
                    }
                }

                Text {
                    text: Math.round(volumeSlider.value) + "%"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 12
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.preferredWidth: 36
                }
            }

            // Toggle Row
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                // WiFi Toggle
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 70
                    radius: 16
                    color: Service.WiFiService.wifiEnabled ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainerHigh

                    Behavior on color { ColorAnimation { duration: M3Theme.animNormal } }

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: Service.WiFiService.wifiEnabled ? "wifi" : "wifi_off"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 24
                            color: Service.WiFiService.wifiEnabled ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "WiFi"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            color: Service.WiFiService.wifiEnabled ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Service.WiFiService.toggleWifi()
                    }
                }

                // Night Light Toggle
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 70
                    radius: 16
                    color: Service.SettingsService.nightLightSettings.enabled ? M3Theme.m3TertiaryContainer : M3Theme.m3SurfaceContainerHigh

                    Behavior on color { ColorAnimation { duration: M3Theme.animNormal } }

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "nightlight"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 24
                            color: Service.SettingsService.nightLightSettings.enabled ? M3Theme.m3OnTertiaryContainer : M3Theme.m3OnSurfaceVariant
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "Night Light"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            color: Service.SettingsService.nightLightSettings.enabled ? M3Theme.m3OnTertiaryContainer : M3Theme.m3OnSurfaceVariant
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Service.SettingsService.setNightLightEnabled(!Service.SettingsService.nightLightSettings.enabled)
                    }
                }

                // DND Toggle
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 70
                    radius: 16
                    color: Service.NotificationService.dndEnabled ? M3Theme.m3ErrorContainer : M3Theme.m3SurfaceContainerHigh

                    Behavior on color { ColorAnimation { duration: M3Theme.animNormal } }

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: Service.NotificationService.dndEnabled ? "do_not_disturb_on" : "do_not_disturb_off"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 24
                            color: Service.NotificationService.dndEnabled ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurfaceVariant
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "DND"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            color: Service.NotificationService.dndEnabled ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurfaceVariant
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Service.NotificationService.toggleDnd()
                    }
                }

                // Power Profile
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 70
                    radius: 16
                    color: Service.PowerProfileService.profile === PowerProfile.Performance ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainerHigh

                    Behavior on color { ColorAnimation { duration: M3Theme.animNormal } }

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: Service.PowerProfileService.getIcon()
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 24
                            color: Service.PowerProfileService.profile === PowerProfile.Performance ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: Service.PowerProfileService.getName()
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 10
                            color: Service.PowerProfileService.profile === PowerProfile.Performance ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Service.PowerProfileService.cycleProfile()
                    }
                }
            }

            // Action Buttons Row
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Repeater {
                    model: [
                        { icon: "screenshot_monitor", label: "Screenshot", action: "screenshot" },
                        { icon: "colorize", label: "Color Pick", action: "colorpick" },
                        { icon: "wallpaper", label: "Wallpaper", action: "wallpaper" },
                        { icon: "settings", label: "Settings", action: "settings" }
                    ]

                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 70
                        radius: 16
                        color: actionMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh

                        Behavior on color { ColorAnimation { duration: M3Theme.animNormal } }

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 4

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.icon
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 24
                                color: M3Theme.m3Primary
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.label
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 11
                                color: M3Theme.m3OnSurfaceVariant
                            }
                        }

                        MouseArea {
                            id: actionMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                switch(modelData.action) {
                                    case "screenshot":
                                        screenshotProcess.running = true;
                                        popup.close();
                                        break;
                                    case "colorpick":
                                        colorPickerProcess.running = true;
                                        popup.close();
                                        break;
                                    case "wallpaper":
                                        Service.IpcService.openWallpaperPicker();
                                        popup.close();
                                        break;
                                    case "settings":
                                        Service.IpcService.openSettings();
                                        popup.close();
                                        break;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
