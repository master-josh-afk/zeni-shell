import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// FloatingActionButton - Material 3 styled FAB component
// ============================================================================
// A prominent button for the primary action on a screen.
//
// Usage:
//   FloatingActionButton {
//       icon: "add"
//       onClicked: createNewItem()
//   }
//
//   // Extended FAB with label
//   FloatingActionButton {
//       icon: "edit"
//       text: "Compose"
//       extended: true
//   }
//
//   // Small FAB
//   FloatingActionButton {
//       icon: "add"
//       size: "small"
//   }
// ============================================================================

Rectangle {
    id: fab

    // ========================================
    // Public Properties
    // ========================================

    // Material Symbol icon (required)
    property string icon: "add"

    // Optional label text (for extended FAB)
    property string text: ""

    // Extended mode (shows text label)
    property bool extended: text !== ""

    // Size: "small", "medium", "large"
    property string size: "medium"

    // Color variant: "primary", "secondary", "tertiary", "surface"
    property string variant: "primary"

    // Enable/disable state
    property bool enabled: true

    // ========================================
    // Signals
    // ========================================

    signal clicked
    signal pressed
    signal released

    // ========================================
    // Computed Properties
    // ========================================

    readonly property int fabSize: {
        if (extended)
            return 56;
        switch (size) {
        case "small":
            return 40;
        case "large":
            return 96;
        default:
            return 56;
        }
    }

    readonly property int iconSize: {
        if (extended)
            return 24;
        switch (size) {
        case "small":
            return 24;
        case "large":
            return 36;
        default:
            return 24;
        }
    }

    readonly property int fabRadius: {
        switch (size) {
        case "small":
            return 12;
        case "large":
            return 28;
        default:
            return 16;
        }
    }

    readonly property int horizontalPadding: extended ? 16 : 0

    // Colors based on variant
    readonly property color backgroundColor: {
        if (!enabled)
            return M3Theme.m3SurfaceContainerHighest;

        var baseColor;
        switch (variant) {
        case "secondary":
            baseColor = M3Theme.m3SecondaryContainer;
            break;
        case "tertiary":
            baseColor = M3Theme.m3TertiaryContainer;
            break;
        case "surface":
            baseColor = M3Theme.m3SurfaceContainerHigh;
            break;
        case "primary":
        default:
            baseColor = M3Theme.m3PrimaryContainer;
            break;
        }

        if (mouseArea.pressed)
            return Qt.darker(baseColor, 1.1);
        if (mouseArea.containsMouse)
            return Qt.lighter(baseColor, 1.05);
        return baseColor;
    }

    readonly property color contentColor: {
        if (!enabled)
            return M3Theme.m3OnSurfaceVariant;

        switch (variant) {
        case "secondary":
            return M3Theme.m3OnSecondaryContainer;
        case "tertiary":
            return M3Theme.m3OnTertiaryContainer;
        case "surface":
            return M3Theme.m3Primary;
        case "primary":
        default:
            return M3Theme.m3OnPrimaryContainer;
        }
    }

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: extended ? contentRow.implicitWidth + horizontalPadding * 2 : fabSize
    implicitHeight: fabSize

    radius: fabRadius
    color: backgroundColor

    opacity: enabled ? 1 : 0.6

    Behavior on color {
        ColorAnimation {
            duration: M3Theme.animNormal
        }
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: M3Theme.animMedium
            easing.type: Easing.OutCubic
        }
    }

    // Scale on press
    scale: mouseArea.pressed && enabled ? 0.95 : 1.0

    Behavior on scale {
        NumberAnimation {
            duration: M3Theme.animFast
            easing.type: Easing.OutCubic
        }
    }

    // ========================================
    // Elevation Shadow
    // ========================================

    Rectangle {
        visible: enabled
        anchors.fill: parent
        anchors.topMargin: 4
        anchors.leftMargin: 2
        anchors.rightMargin: 2
        radius: parent.radius
        color: Qt.rgba(0, 0, 0, 0.2)
        z: -1
    }

    Rectangle {
        visible: enabled
        anchors.fill: parent
        anchors.topMargin: 2
        anchors.leftMargin: 1
        anchors.rightMargin: 1
        radius: parent.radius
        color: Qt.rgba(0, 0, 0, 0.1)
        z: -1
    }

    // ========================================
    // Content
    // ========================================

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: 12

        // Icon
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: icon
            font.family: "Material Symbols Outlined"
            font.pixelSize: iconSize
            color: contentColor

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animNormal
                }
            }
        }

        // Label (for extended FAB)
        Text {
            visible: extended
            anchors.verticalCenter: parent.verticalCenter
            text: fab.text
            font.family: M3Theme.fontFamily
            font.pixelSize: 14
            font.weight: Font.Medium
            color: contentColor

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animNormal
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
        hoverEnabled: enabled
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        onClicked: {
            if (enabled) {
                fab.clicked();
            }
        }

        onPressed: {
            if (enabled) {
                fab.pressed();
            }
        }

        onReleased: {
            if (enabled) {
                fab.released();
            }
        }
    }
}
