import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// Badge - Material 3 styled badge component
// ============================================================================
// A small indicator for showing notification counts or status.
//
// Usage:
//   Badge { }  // Simple dot badge
//
//   Badge {
//       count: 5  // Shows "5"
//   }
//
//   Badge {
//       count: 100  // Shows "99+"
//       maxCount: 99
//   }
//
//   // Attached to another item
//   Item {
//       IconButton { icon: "notifications" }
//       Badge {
//           count: 3
//           anchors.top: parent.top
//           anchors.right: parent.right
//       }
//   }
// ============================================================================

Rectangle {
    id: badge

    // ========================================
    // Public Properties
    // ========================================

    // Count to display (0 or negative = dot badge)
    property int count: 0

    // Maximum count before showing "N+"
    property int maxCount: 99

    // Show/hide the badge
    property bool showBadge: true

    // Size variant: "small" (dot), "large" (with number)
    property string size: count > 0 ? "large" : "small"

    // Custom color
    property color badgeColor: M3Theme.m3Error
    property color textColor: M3Theme.m3OnError

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool isSmall: size === "small" || count <= 0
    readonly property bool isLarge: size === "large" && count > 0
    readonly property string displayText: count > maxCount ? maxCount + "+" : count.toString()

    readonly property int smallSize: 6
    readonly property int largeHeight: 16
    readonly property int minLargeWidth: 16
    readonly property int horizontalPadding: 4

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: isSmall ? smallSize : Math.max(minLargeWidth, badgeText.implicitWidth + horizontalPadding * 2)
    implicitHeight: isSmall ? smallSize : largeHeight

    radius: height / 2
    color: badgeColor

    visible: showBadge

    // Pop-in animation
    scale: showBadge ? 1 : 0
    transformOrigin: Item.Center

    Behavior on scale {
        NumberAnimation {
            duration: M3Theme.animMedium
            easing.type: Easing.OutBack
        }
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: M3Theme.animNormal
            easing.type: Easing.OutCubic
        }
    }

    Behavior on implicitHeight {
        NumberAnimation {
            duration: M3Theme.animNormal
            easing.type: Easing.OutCubic
        }
    }

    // ========================================
    // Content
    // ========================================

    Text {
        id: badgeText
        anchors.centerIn: parent
        visible: badge.isLarge
        text: badge.displayText
        font.family: M3Theme.fontFamily
        font.pixelSize: 11
        font.weight: Font.Medium
        color: badge.textColor
    }
}
