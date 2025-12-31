import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

import "../../../service" as Service
import "../../theme"

// Zenith OSD - Top Right Horizontal Slider Style
PanelWindow {
    id: osd

    required property var screen

    // OSD Type
    readonly property int typeVolume: 0
    readonly property int typeBrightness: 1

    property int osdType: typeVolume
    property bool isVisible: false
    property int displayValue: 0
    property bool isMuted: false

    // Horizontal pill design
    implicitWidth: 180
    implicitHeight: 44

    // Position at top right
    anchors {
        top: true
        right: true
    }

    margins {
        top: 44  // Below the bar
        right: 12
    }

    // Layer shell configuration
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    exclusionMode: ExclusionMode.Ignore

    // Click-through
    mask: Region {}

    visible: osd.isVisible

    color: "transparent"

    // Hide timer
    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: osd.isVisible = false
    }

    // Listen for Volume changes
    Connections {
        target: Service.VolumeService
        function onVolumeUpdated() {
            osd.showVolume();
        }
        function onMuteUpdated() {
            osd.showVolume();
        }
    }

    // Listen for Brightness changes
    Connections {
        target: Service.BrightnessService
        function onBrightnessUpdated() {
            osd.showBrightness();
        }
    }

    // Listen for IPC signals
    Connections {
        target: Service.IpcService
        function onShowVolumeOsd() {
            osd.showVolume();
        }
        function onShowBrightnessOsd() {
            osd.showBrightness();
        }
    }

    function showVolume() {
        osd.osdType = osd.typeVolume;
        osd.displayValue = Service.VolumeService.volume;
        osd.isMuted = Service.VolumeService.muted;
        osd.isVisible = true;
        hideTimer.restart();
    }

    function showBrightness() {
        osd.osdType = osd.typeBrightness;
        osd.displayValue = Service.BrightnessService.brightness;
        osd.isMuted = false;
        osd.isVisible = true;
        hideTimer.restart();
    }

    // Main OSD pill
    Rectangle {
        id: osdCard
        anchors.fill: parent

        radius: 22
        color: M3Theme.m3SurfaceContainer
        border.color: M3Theme.m3OutlineVariant
        border.width: 1

        opacity: osd.isVisible ? 1 : 0
        scale: osd.isVisible ? 1 : 0.9

        transformOrigin: Item.Right

        Behavior on opacity {
            NumberAnimation { duration: M3Theme.animNormal; easing.type: Easing.OutCubic }
        }

        Behavior on scale {
            NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 14
            spacing: 10

            // Icon
            Text {
                text: {
                    if (osd.osdType === osd.typeVolume) {
                        if (osd.isMuted) return "volume_off";
                        if (osd.displayValue === 0) return "volume_mute";
                        if (osd.displayValue < 50) return "volume_down";
                        return "volume_up";
                    } else {
                        if (osd.displayValue < 30) return "brightness_low";
                        if (osd.displayValue < 70) return "brightness_medium";
                        return "brightness_high";
                    }
                }
                font.family: "Material Symbols Outlined"
                font.pixelSize: 22
                color: osd.isMuted ? M3Theme.m3Error : M3Theme.m3OnSurfaceVariant

                Behavior on color {
                    ColorAnimation { duration: M3Theme.animNormal }
                }
            }

            // Slider track
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 6

                // Background track
                Rectangle {
                    anchors.fill: parent
                    radius: 3
                    color: M3Theme.m3SurfaceContainerHighest
                }

                // Progress fill
                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: parent.width * (osd.isMuted ? 0 : osd.displayValue / 100)
                    radius: 3
                    color: osd.isMuted ? M3Theme.m3Error : M3Theme.m3Primary

                    Behavior on width {
                        NumberAnimation { duration: M3Theme.animNormal; easing.type: Easing.OutCubic }
                    }

                    Behavior on color {
                        ColorAnimation { duration: M3Theme.animNormal }
                    }
                }
            }
        }
    }
}
