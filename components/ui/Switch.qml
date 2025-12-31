import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// Switch - Material 3 styled switch/toggle component
// ============================================================================
// A toggle switch for binary on/off states.
//
// Usage:
//   Switch {
//       checked: settings.enabled
//       onCheckedChanged: settings.enabled = checked
//   }
//
//   // With label
//   Switch {
//       text: "Enable notifications"
//       checked: true
//   }
// ============================================================================

Item {
    id: switchControl

    // ========================================
    // Public Properties
    // ========================================

    // Toggle state
    property bool checked: false

    // Optional label text
    property string text: ""

    // Enable/disable state
    property bool enabled: true

    // Icon to show inside handle when checked (optional)
    property string checkedIcon: ""

    // Icon to show inside handle when unchecked (optional)
    property string uncheckedIcon: ""

    // ========================================
    // Signals
    // ========================================

    signal toggled(bool isChecked)
    signal clicked

    // ========================================
    // Computed Properties
    // ========================================

    readonly property int trackWidth: 52
    readonly property int trackHeight: 32
    readonly property int handleSizeOff: 16
    readonly property int handleSizeOn: 24
    readonly property int handleSize: checked ? handleSizeOn : handleSizeOff
    readonly property int handleMargin: 4

    // Track colors
    readonly property color trackColorOff: enabled ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh
    readonly property color trackColorOn: enabled ? M3Theme.m3Primary : M3Theme.m3SurfaceContainerHighest
    readonly property color trackBorderColorOff: enabled ? M3Theme.m3Outline : M3Theme.m3OutlineVariant
    readonly property color trackBorderColorOn: "transparent"

    // Handle colors
    readonly property color handleColorOff: enabled ? M3Theme.m3Outline : M3Theme.m3OnSurfaceVariant
    readonly property color handleColorOn: enabled ? M3Theme.m3OnPrimary : M3Theme.m3Outline

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: switchRow.implicitWidth
    implicitHeight: Math.max(trackHeight, textLabel.implicitHeight)

    opacity: enabled ? 1 : 0.6

    // ========================================
    // Content
    // ========================================

    Row {
        id: switchRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        layoutDirection: Qt.LeftToRight

        // Switch track
        Rectangle {
            id: track
            width: trackWidth
            height: trackHeight
            radius: trackHeight / 2
            color: checked ? trackColorOn : trackColorOff
            border.width: checked ? 0 : 2
            border.color: checked ? trackBorderColorOn : trackBorderColorOff

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animMedium
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on border.color {
                ColorAnimation {
                    duration: M3Theme.animMedium
                    easing.type: Easing.OutCubic
                }
            }

            // Handle
            Rectangle {
                id: handle
                anchors.verticalCenter: parent.verticalCenter

                x: checked ? (trackWidth - width - handleMargin) : handleMargin
                width: mouseArea.pressed ? handleSizeOn : handleSize
                height: mouseArea.pressed ? handleSizeOn : handleSize
                radius: height / 2

                color: checked ? handleColorOn : handleColorOff

                Behavior on x {
                    NumberAnimation {
                        duration: M3Theme.animMedium
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on width {
                    NumberAnimation {
                        duration: M3Theme.animNormal
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on height {
                    NumberAnimation {
                        duration: M3Theme.animNormal
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on color {
                    ColorAnimation {
                        duration: M3Theme.animMedium
                        easing.type: Easing.OutCubic
                    }
                }

                // Handle shadow
                Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: 1
                    radius: parent.radius
                    color: Qt.rgba(0, 0, 0, 0.15)
                    z: -1
                }

                // Icon inside handle
                Text {
                    anchors.centerIn: parent
                    visible: (checked && checkedIcon !== "") || (!checked && uncheckedIcon !== "")
                    text: checked ? checkedIcon : uncheckedIcon
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 16
                    color: checked ? M3Theme.m3OnPrimaryContainer : M3Theme.m3SurfaceContainerHighest

                    Behavior on color {
                        ColorAnimation {
                            duration: M3Theme.animMedium
                        }
                    }
                }
            }

            // Hover/press state layer
            Rectangle {
                anchors.centerIn: handle
                width: 40
                height: 40
                radius: 20
                color: checked ? M3Theme.m3Primary : M3Theme.m3OnSurface
                opacity: mouseArea.containsMouse ? 0.08 : (mouseArea.pressed ? 0.12 : 0)
                visible: enabled

                Behavior on opacity {
                    NumberAnimation {
                        duration: M3Theme.animNormal
                    }
                }
            }

            // Interactive area
            MouseArea {
                id: mouseArea
                anchors.fill: parent
                anchors.margins: -8
                hoverEnabled: enabled
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                onClicked: {
                    if (enabled) {
                        switchControl.checked = !switchControl.checked;
                        switchControl.toggled(switchControl.checked);
                        switchControl.clicked();
                    }
                }
            }
        }

        // Label text
        Text {
            id: textLabel
            visible: text !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: switchControl.text
            font.family: M3Theme.fontFamily
            font.pixelSize: 14
            color: enabled ? M3Theme.m3OnSurface : M3Theme.m3OnSurfaceVariant

            MouseArea {
                anchors.fill: parent
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    if (enabled) {
                        switchControl.checked = !switchControl.checked;
                        switchControl.toggled(switchControl.checked);
                        switchControl.clicked();
                    }
                }
            }
        }
    }
}
