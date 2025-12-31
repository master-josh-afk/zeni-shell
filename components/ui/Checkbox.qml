import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// Checkbox - Material 3 styled checkbox component
// ============================================================================
// A checkbox control for binary selection with optional label.
//
// Usage:
//   Checkbox {
//       checked: true
//       onCheckedChanged: console.log("Checked:", checked)
//   }
//
//   // With label
//   Checkbox {
//       text: "Accept terms and conditions"
//       checked: settings.accepted
//   }
//
//   // Indeterminate state
//   Checkbox {
//       text: "Select all"
//       indeterminate: someSelected && !allSelected
//   }
// ============================================================================

Item {
    id: checkbox

    // ========================================
    // Public Properties
    // ========================================

    // Checked state
    property bool checked: false

    // Indeterminate state (shows dash instead of check)
    property bool indeterminate: false

    // Optional label text
    property string text: ""

    // Enable/disable state
    property bool enabled: true

    // Error state
    property bool error: false

    // ========================================
    // Signals
    // ========================================

    signal toggled(bool isChecked)
    signal clicked

    // ========================================
    // Computed Properties
    // ========================================

    readonly property int boxSize: 20
    readonly property int iconSize: 18
    readonly property bool hasLabel: text !== ""

    // Colors
    readonly property color boxColor: {
        if (!enabled)
            return checked || indeterminate ? M3Theme.m3OnSurfaceVariant : "transparent";
        if (error)
            return checked || indeterminate ? M3Theme.m3Error : "transparent";
        if (checked || indeterminate)
            return M3Theme.m3Primary;
        return "transparent";
    }

    readonly property color borderColor: {
        if (!enabled)
            return M3Theme.m3OnSurfaceVariant;
        if (error)
            return M3Theme.m3Error;
        if (checked || indeterminate)
            return "transparent";
        return M3Theme.m3OnSurfaceVariant;
    }

    readonly property color checkColor: {
        if (!enabled)
            return M3Theme.m3Surface;
        return M3Theme.m3OnPrimary;
    }

    readonly property color labelColor: {
        if (!enabled)
            return M3Theme.m3OnSurfaceVariant;
        if (error)
            return M3Theme.m3Error;
        return M3Theme.m3OnSurface;
    }

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: checkboxRow.implicitWidth
    implicitHeight: Math.max(boxSize, labelText.implicitHeight)

    opacity: enabled ? 1 : 0.6

    // ========================================
    // Content
    // ========================================

    Row {
        id: checkboxRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        // Checkbox box
        Item {
            width: 40
            height: 40
            anchors.verticalCenter: parent.verticalCenter

            // State layer (hover/press indicator)
            Rectangle {
                anchors.centerIn: parent
                width: 40
                height: 40
                radius: 20
                color: {
                    if (mouseArea.pressed)
                        return checked ? Qt.rgba(M3Theme.m3Primary.r, M3Theme.m3Primary.g, M3Theme.m3Primary.b, 0.12) : Qt.rgba(M3Theme.m3OnSurface.r, M3Theme.m3OnSurface.g, M3Theme.m3OnSurface.b, 0.12);
                    if (mouseArea.containsMouse)
                        return checked ? Qt.rgba(M3Theme.m3Primary.r, M3Theme.m3Primary.g, M3Theme.m3Primary.b, 0.08) : Qt.rgba(M3Theme.m3OnSurface.r, M3Theme.m3OnSurface.g, M3Theme.m3OnSurface.b, 0.08);
                    return "transparent";
                }
                visible: enabled

                Behavior on color {
                    ColorAnimation {
                        duration: M3Theme.animNormal
                    }
                }
            }

            // The actual checkbox
            Rectangle {
                id: box
                anchors.centerIn: parent
                width: boxSize
                height: boxSize
                radius: 2

                color: boxColor
                border.width: checked || indeterminate ? 0 : 2
                border.color: borderColor

                Behavior on color {
                    ColorAnimation {
                        duration: M3Theme.animNormal
                    }
                }

                Behavior on border.color {
                    ColorAnimation {
                        duration: M3Theme.animNormal
                    }
                }

                // Scale animation on toggle
                scale: mouseArea.pressed ? 0.9 : 1.0

                Behavior on scale {
                    NumberAnimation {
                        duration: M3Theme.animFast
                        easing.type: Easing.OutCubic
                    }
                }

                // Check icon
                Text {
                    anchors.centerIn: parent
                    visible: checked && !indeterminate
                    text: "check"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: iconSize
                    color: checkColor

                    // Pop-in animation
                    scale: checked ? 1 : 0

                    Behavior on scale {
                        NumberAnimation {
                            duration: M3Theme.animNormal
                            easing.type: Easing.OutBack
                        }
                    }
                }

                // Indeterminate icon (dash)
                Rectangle {
                    anchors.centerIn: parent
                    visible: indeterminate
                    width: 12
                    height: 2
                    radius: 1
                    color: checkColor

                    // Pop-in animation
                    scale: indeterminate ? 1 : 0

                    Behavior on scale {
                        NumberAnimation {
                            duration: M3Theme.animNormal
                            easing.type: Easing.OutBack
                        }
                    }
                }
            }
        }

        // Label
        Text {
            id: labelText
            visible: hasLabel
            anchors.verticalCenter: parent.verticalCenter
            text: checkbox.text
            font.family: M3Theme.fontFamily
            font.pixelSize: 14
            color: labelColor
            wrapMode: Text.WordWrap

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animNormal
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    if (enabled) {
                        checkbox.checked = !checkbox.checked;
                        checkbox.toggled(checkbox.checked);
                        checkbox.clicked();
                    }
                }
            }
        }
    }

    // ========================================
    // Interaction
    // ========================================

    MouseArea {
        id: mouseArea
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 40
        height: 40
        hoverEnabled: enabled
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        onClicked: {
            if (enabled) {
                if (indeterminate) {
                    checkbox.indeterminate = false;
                    checkbox.checked = true;
                } else {
                    checkbox.checked = !checkbox.checked;
                }
                checkbox.toggled(checkbox.checked);
                checkbox.clicked();
            }
        }
    }
}
