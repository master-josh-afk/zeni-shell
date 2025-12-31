import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// Tooltip - Material 3 styled tooltip component
// ============================================================================
// A small popup that displays contextual information on hover.
//
// Usage:
//   // Attach to an item
//   Item {
//       id: myButton
//       // ... button content
//
//       Tooltip {
//           text: "Click to save"
//           target: myButton
//       }
//   }
//
//   // Plain tooltip (manual positioning)
//   Tooltip {
//       text: "Information"
//       visible: someCondition
//       x: 100
//       y: 200
//   }
// ============================================================================

Rectangle {
    id: tooltip

    // ========================================
    // Public Properties
    // ========================================

    // Tooltip text (required)
    property string text: ""

    // Target item to attach to (optional)
    property Item target: null

    // Delay before showing (ms)
    property int delay: 500

    // Position relative to target: "top", "bottom", "left", "right"
    property string position: "top"

    // Offset from target
    property int offset: 8

    // Maximum width before text wraps
    property int maxWidth: 200

    // Custom colors
    property color backgroundColor: M3Theme.m3SurfaceContainerHighest
    property color textColor: M3Theme.m3OnSurface
    property color borderColor: M3Theme.m3OutlineVariant

    // Rich text support
    property bool richText: false

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool hasTarget: target !== null
    readonly property bool isHovered: hasTarget && targetHoverHandler.hovered

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: Math.min(maxWidth, tooltipText.implicitWidth + 16)
    implicitHeight: tooltipText.implicitHeight + 12

    radius: 4
    color: backgroundColor
    border.color: borderColor
    border.width: 1

    // Show/hide based on hover state
    visible: hasTarget ? (isHovered && showTimer.triggered) : tooltip.visible
    opacity: visible ? 1 : 0

    // Position relative to target
    x: {
        if (!hasTarget || !target)
            return 0;
        var targetGlobal = target.mapToGlobal(0, 0);
        var parentGlobal = parent ? parent.mapToGlobal(0, 0) : Qt.point(0, 0);
        var targetX = targetGlobal.x - parentGlobal.x;

        switch (position) {
        case "left":
            return targetX - width - offset;
        case "right":
            return targetX + target.width + offset;
        case "top":
        case "bottom":
        default:
            return targetX + (target.width - width) / 2;
        }
    }

    y: {
        if (!hasTarget || !target)
            return 0;
        var targetGlobal = target.mapToGlobal(0, 0);
        var parentGlobal = parent ? parent.mapToGlobal(0, 0) : Qt.point(0, 0);
        var targetY = targetGlobal.y - parentGlobal.y;

        switch (position) {
        case "top":
            return targetY - height - offset;
        case "bottom":
            return targetY + target.height + offset;
        case "left":
        case "right":
        default:
            return targetY + (target.height - height) / 2;
        }
    }

    // Appear above other content
    z: 1000

    // ========================================
    // Animations
    // ========================================

    Behavior on opacity {
        NumberAnimation {
            duration: M3Theme.animNormal
            easing.type: Easing.OutCubic
        }
    }

    // Pop-in scale effect
    scale: visible ? 1 : 0.9
    transformOrigin: {
        switch (position) {
        case "top":
            return Item.Bottom;
        case "bottom":
            return Item.Top;
        case "left":
            return Item.Right;
        case "right":
            return Item.Left;
        default:
            return Item.Center;
        }
    }

    Behavior on scale {
        NumberAnimation {
            duration: M3Theme.animNormal
            easing.type: Easing.OutCubic
        }
    }

    // ========================================
    // Shadow
    // ========================================

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 2
        anchors.leftMargin: 1
        anchors.rightMargin: -1
        radius: parent.radius
        color: Qt.rgba(0, 0, 0, 0.15)
        z: -1
    }

    // ========================================
    // Content
    // ========================================

    Text {
        id: tooltipText
        anchors.centerIn: parent
        width: Math.min(implicitWidth, maxWidth - 16)

        text: tooltip.text
        font.family: M3Theme.fontFamily
        font.pixelSize: 12
        color: textColor
        wrapMode: Text.WordWrap
        horizontalAlignment: Text.AlignHCenter
        textFormat: richText ? Text.RichText : Text.PlainText
    }

    // ========================================
    // Hover Detection (for target)
    // ========================================

    HoverHandler {
        id: targetHoverHandler
        target: tooltip.target
        enabled: hasTarget

        onHoveredChanged: {
            if (hovered) {
                showTimer.start();
            } else {
                showTimer.stop();
                showTimer.triggered = false;
            }
        }
    }

    // ========================================
    // Delay Timer
    // ========================================

    Timer {
        id: showTimer
        interval: tooltip.delay
        repeat: false
        property bool triggered: false

        onTriggered: {
            triggered = true;
        }
    }

    // ========================================
    // Public Functions
    // ========================================

    function show() {
        visible = true;
    }

    function hide() {
        visible = false;
    }
}
