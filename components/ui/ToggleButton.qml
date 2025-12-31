import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// ToggleButton - Material 3 styled toggle button with on/off states
// ============================================================================
// A button that toggles between two states, useful for binary choices.
//
// Usage:
//   ToggleButton {
//       text: "Dark Mode"
//       icon: "dark_mode"
//       toggled: settings.darkMode
//       onToggled: settings.darkMode = toggled
//   }
// ============================================================================

Rectangle {
    id: toggleButton

    // ========================================
    // Public Properties
    // ========================================

    // Button text
    property string text: ""

    // Material Symbol icon (optional)
    property string icon: ""

    // Icon when toggled (optional, defaults to icon)
    property string toggledIcon: ""

    // Toggle state
    property bool toggled: false

    // Enable/disable state
    property bool enabled: true

    // Size: "small", "medium", "large"
    property string size: "medium"

    // ========================================
    // Signals
    // ========================================

    signal clicked
    signal stateToggled(bool newState)

    // ========================================
    // Computed Properties
    // ========================================

    readonly property string displayIcon: toggled && toggledIcon !== "" ? toggledIcon : icon

    readonly property int buttonHeight: {
        switch (size) {
        case "small":
            return 32;
        case "large":
            return 48;
        default:
            return 40;
        }
    }

    readonly property int fontSize: {
        switch (size) {
        case "small":
            return 12;
        case "large":
            return 16;
        default:
            return 14;
        }
    }

    readonly property int iconSize: {
        switch (size) {
        case "small":
            return 16;
        case "large":
            return 22;
        default:
            return 18;
        }
    }

    readonly property int horizontalPadding: {
        if (icon !== "" && text === "")
            return buttonHeight / 2 - iconSize / 2;
        switch (size) {
        case "small":
            return 12;
        case "large":
            return 24;
        default:
            return 16;
        }
    }

    // Colors based on toggle state
    readonly property color backgroundColor: {
        if (!enabled)
            return M3Theme.m3SurfaceContainerHighest;

        if (toggled) {
            return mouseArea.pressed ? Qt.darker(M3Theme.m3SecondaryContainer, 1.1) : (mouseArea.containsMouse ? Qt.lighter(M3Theme.m3SecondaryContainer, 1.05) : M3Theme.m3SecondaryContainer);
        } else {
            return mouseArea.pressed ? M3Theme.m3SurfaceContainerHighest : (mouseArea.containsMouse ? M3Theme.m3SurfaceContainerHigh : M3Theme.m3SurfaceContainer);
        }
    }

    readonly property color textColor: {
        if (!enabled)
            return M3Theme.m3OnSurfaceVariant;

        if (toggled) {
            return M3Theme.m3OnSecondaryContainer;
        } else {
            return M3Theme.m3OnSurfaceVariant;
        }
    }

    readonly property color borderColor: {
        if (!enabled)
            return M3Theme.m3OutlineVariant;

        if (toggled) {
            return "transparent";
        } else {
            return M3Theme.m3Outline;
        }
    }

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: contentRow.implicitWidth + horizontalPadding * 2
    implicitHeight: buttonHeight
    radius: buttonHeight / 2

    color: backgroundColor
    opacity: enabled ? 1 : 0.6

    border.color: borderColor
    border.width: toggled ? 0 : 1

    Behavior on color {
        ColorAnimation {
            duration: M3Theme.animMedium
        }
    }

    Behavior on border.color {
        ColorAnimation {
            duration: M3Theme.animMedium
        }
    }

    Behavior on scale {
        NumberAnimation {
            duration: M3Theme.animFast
            easing.type: Easing.OutCubic
        }
    }

    // Press scale effect
    scale: mouseArea.pressed && enabled ? 0.97 : 1.0

    // ========================================
    // Content
    // ========================================

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: text !== "" && icon !== "" ? 8 : 0

        // Check icon (shown when toggled)
        Text {
            visible: toggled && icon === ""
            anchors.verticalCenter: parent.verticalCenter
            text: "check"
            font.family: "Material Symbols Outlined"
            font.pixelSize: iconSize
            color: textColor

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animMedium
                }
            }
        }

        // Custom icon
        Text {
            visible: displayIcon !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: displayIcon
            font.family: "Material Symbols Outlined"
            font.pixelSize: iconSize
            color: textColor

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animMedium
                }
            }
        }

        // Label
        Text {
            visible: text !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: toggleButton.text
            font.family: M3Theme.fontFamily
            font.pixelSize: fontSize
            font.weight: Font.Medium
            color: textColor

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animMedium
                }
            }
        }
    }

    // ========================================
    // Interaction
    // ========================================

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        onClicked: {
            if (enabled) {
                toggleButton.toggled = !toggleButton.toggled;
                toggleButton.stateToggled(toggleButton.toggled);
                toggleButton.clicked();
            }
        }
    }
}
