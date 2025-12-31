import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// IconButton - Material 3 styled icon-only button
// ============================================================================
// A circular button component for icon-only actions.
//
// Usage:
//   IconButton {
//       icon: "settings"
//       variant: "standard"  // "standard", "filled", "tonal", "outlined"
//       onClicked: openSettings()
//   }
// ============================================================================

Rectangle {
    id: iconButton

    // ========================================
    // Public Properties
    // ========================================

    // Material Symbol icon name (required)
    property string icon: "circle"

    // Button variant: "standard", "filled", "tonal", "outlined"
    property string variant: "standard"

    // Size: "small", "medium", "large"
    property string size: "medium"

    // Enable/disable state
    property bool enabled: true

    // Toggle mode (stays highlighted when toggled)
    property bool toggleable: false
    property bool toggled: false

    // Tooltip text
    property string tooltip: ""

    // ========================================
    // Signals
    // ========================================

    signal clicked
    signal pressed
    signal released

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool isStandard: variant === "standard"
    readonly property bool isFilled: variant === "filled"
    readonly property bool isTonal: variant === "tonal"
    readonly property bool isOutlined: variant === "outlined"

    readonly property int buttonSize: {
        switch (size) {
        case "small":
            return 32;
        case "large":
            return 48;
        default:
            return 40;
        }
    }

    readonly property int iconSize: {
        switch (size) {
        case "small":
            return 18;
        case "large":
            return 26;
        default:
            return 22;
        }
    }

    // Background color based on variant and state
    readonly property color backgroundColor: {
        if (!enabled) {
            return isStandard ? "transparent" : M3Theme.m3SurfaceContainerHighest;
        }

        var isActive = toggled && toggleable;

        switch (variant) {
        case "filled":
            if (isActive)
                return M3Theme.m3Primary;
            return mouseArea.pressed ? Qt.darker(M3Theme.m3Primary, 1.1) : (mouseArea.containsMouse ? Qt.lighter(M3Theme.m3Primary, 1.1) : M3Theme.m3Primary);
        case "tonal":
            if (isActive)
                return M3Theme.m3SecondaryContainer;
            return mouseArea.pressed ? Qt.darker(M3Theme.m3SecondaryContainer, 1.1) : (mouseArea.containsMouse ? M3Theme.m3SecondaryContainer : M3Theme.m3SurfaceContainerHighest);
        case "outlined":
            if (isActive)
                return M3Theme.m3SecondaryContainer;
            return mouseArea.pressed ? M3Theme.m3SurfaceContainerHighest : (mouseArea.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent");
        case "standard":
        default:
            if (isActive)
                return M3Theme.m3SurfaceContainerHighest;
            return mouseArea.pressed ? M3Theme.m3SurfaceContainerHighest : (mouseArea.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent");
        }
    }

    // Icon color based on variant and state
    readonly property color iconColor: {
        if (!enabled)
            return M3Theme.m3OnSurfaceVariant;

        var isActive = toggled && toggleable;

        switch (variant) {
        case "filled":
            return M3Theme.m3OnPrimary;
        case "tonal":
            if (isActive)
                return M3Theme.m3OnSecondaryContainer;
            return M3Theme.m3OnSurfaceVariant;
        case "outlined":
        case "standard":
        default:
            if (isActive)
                return M3Theme.m3Primary;
            return M3Theme.m3OnSurfaceVariant;
        }
    }

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: buttonSize
    implicitHeight: buttonSize
    radius: buttonSize / 2

    color: backgroundColor
    opacity: enabled ? 1 : 0.6

    border.color: isOutlined ? (enabled ? M3Theme.m3Outline : M3Theme.m3OutlineVariant) : "transparent"
    border.width: isOutlined ? 1 : 0

    Behavior on color {
        ColorAnimation {
            duration: M3Theme.animNormal
        }
    }

    Behavior on scale {
        NumberAnimation {
            duration: M3Theme.animFast
            easing.type: Easing.OutCubic
        }
    }

    // Press scale effect
    scale: mouseArea.pressed && enabled ? 0.92 : 1.0

    // ========================================
    // Content
    // ========================================

    Text {
        anchors.centerIn: parent
        text: icon
        font.family: "Material Symbols Outlined"
        font.pixelSize: iconSize
        color: iconColor

        Behavior on color {
            ColorAnimation {
                duration: M3Theme.animNormal
            }
        }
    }

    // ========================================
    // Tooltip
    // ========================================

    Rectangle {
        id: tooltipBox
        visible: tooltip !== "" && mouseArea.containsMouse && !mouseArea.pressed
        opacity: visible ? 1 : 0

        anchors.top: parent.bottom
        anchors.topMargin: 4
        anchors.horizontalCenter: parent.horizontalCenter

        width: tooltipText.implicitWidth + 16
        height: tooltipText.implicitHeight + 8
        radius: 4

        color: M3Theme.m3SurfaceContainerHighest
        border.color: M3Theme.m3OutlineVariant
        border.width: 1

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animNormal
            }
        }

        Text {
            id: tooltipText
            anchors.centerIn: parent
            text: tooltip
            font.family: M3Theme.fontFamily
            font.pixelSize: 12
            color: M3Theme.m3OnSurface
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
                if (toggleable) {
                    iconButton.toggled = !iconButton.toggled;
                }
                iconButton.clicked();
            }
        }

        onPressed: {
            if (enabled) {
                iconButton.pressed();
            }
        }

        onReleased: {
            if (enabled) {
                iconButton.released();
            }
        }
    }
}
