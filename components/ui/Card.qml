import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// Card - Material 3 styled card container component
// ============================================================================
// A versatile container component for grouping related content.
//
// Usage:
//   Card {
//       variant: "elevated"  // "elevated", "filled", "outlined"
//       content: ColumnLayout {
//           Text { text: "Card content" }
//       }
//   }
//
//   // Or with children directly
//   Card {
//       variant: "filled"
//       ColumnLayout {
//           anchors.fill: parent
//           anchors.margins: 16
//           Text { text: "Direct children" }
//       }
//   }
// ============================================================================

Rectangle {
    id: card

    // ========================================
    // Public Properties
    // ========================================

    // Card variant: "elevated", "filled", "outlined"
    property string variant: "filled"

    // Enable/disable clickable behavior
    property bool clickable: false

    // Enable/disable hover effects
    property bool hoverable: true

    // Custom padding for content
    property int padding: 16

    // Custom radius
    property int cardRadius: 16

    // Content component (alternative to direct children)
    property alias content: contentLoader.sourceComponent
    property alias contentItem: contentLoader.item

    // ========================================
    // Signals
    // ========================================

    signal clicked
    signal pressed
    signal released

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool isElevated: variant === "elevated"
    readonly property bool isFilled: variant === "filled"
    readonly property bool isOutlined: variant === "outlined"

    // Background color based on variant
    readonly property color backgroundColor: {
        switch (variant) {
        case "elevated":
            return mouseArea.pressed && clickable ? M3Theme.m3SurfaceContainerHigh : (mouseArea.containsMouse && hoverable ? M3Theme.m3SurfaceContainerHigh : M3Theme.m3SurfaceContainerLow || M3Theme.m3SurfaceContainer);
        case "outlined":
            return mouseArea.pressed && clickable ? M3Theme.m3SurfaceContainerHighest : (mouseArea.containsMouse && hoverable ? M3Theme.m3SurfaceContainerHigh : M3Theme.m3Surface);
        case "filled":
        default:
            return mouseArea.pressed && clickable ? M3Theme.m3SurfaceContainerHighest : (mouseArea.containsMouse && hoverable ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh);
        }
    }

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: 300
    implicitHeight: contentLoader.item ? contentLoader.item.implicitHeight + padding * 2 : 100

    radius: cardRadius
    color: backgroundColor

    border.color: isOutlined ? M3Theme.m3OutlineVariant : "transparent"
    border.width: isOutlined ? 1 : 0

    Behavior on color {
        ColorAnimation {
            duration: M3Theme.animNormal
        }
    }

    // Press scale effect (only if clickable)
    scale: mouseArea.pressed && clickable ? 0.98 : 1.0

    Behavior on scale {
        NumberAnimation {
            duration: M3Theme.animFast
            easing.type: Easing.OutCubic
        }
    }

    // ========================================
    // Elevation Shadow (for elevated variant)
    // ========================================

    Rectangle {
        id: shadow
        visible: isElevated
        anchors.fill: parent
        anchors.topMargin: 3
        anchors.leftMargin: 1
        anchors.rightMargin: 1
        radius: parent.radius
        color: Qt.rgba(0, 0, 0, 0.15)
        z: -1
    }

    // ========================================
    // Content
    // ========================================

    // Content loader for component-based content
    Loader {
        id: contentLoader
        anchors.fill: parent
        anchors.margins: padding
    }

    // ========================================
    // Interaction
    // ========================================

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: hoverable || clickable
        cursorShape: clickable ? Qt.PointingHandCursor : Qt.ArrowCursor

        // Don't consume events if not clickable (allow children to handle)
        propagateComposedEvents: !clickable

        onClicked: function (mouse) {
            if (clickable) {
                card.clicked();
            } else {
                mouse.accepted = false;
            }
        }

        onPressed: function (mouse) {
            if (clickable) {
                card.pressed();
            } else {
                mouse.accepted = false;
            }
        }

        onReleased: {
            if (clickable) {
                card.released();
            }
        }
    }
}
