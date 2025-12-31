import QtQuick
import "../theme"

// ============================================================================
// Divider - Material 3 styled divider for visual separation
// ============================================================================
// A simple line component for separating content sections.
//
// Usage:
//   Divider { }                           // Full-width horizontal
//   Divider { orientation: "vertical" }   // Full-height vertical
//   Divider { inset: true }               // With left/right margins
//   Divider { middleInset: true }         // With both side margins
// ============================================================================

Rectangle {
    id: divider

    // ========================================
    // Public Properties
    // ========================================

    // Orientation: "horizontal" or "vertical"
    property string orientation: "horizontal"

    // Inset options (add margins)
    property bool inset: false          // Left inset only (for list items)
    property bool middleInset: false    // Both sides inset
    property int insetAmount: 16        // Inset margin size

    // Thickness of the divider line
    property int thickness: 1

    // Custom color (defaults to outlineVariant)
    property color dividerColor: M3Theme.m3OutlineVariant

    // Opacity (for subtle dividers)
    property real dividerOpacity: 1.0

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool isHorizontal: orientation === "horizontal"
    readonly property bool isVertical: orientation === "vertical"

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: isHorizontal ? 100 : thickness
    implicitHeight: isVertical ? 100 : thickness

    color: dividerColor
    opacity: dividerOpacity

    // ========================================
    // Animation
    // ========================================

    Behavior on opacity {
        NumberAnimation {
            duration: M3Theme.animNormal
        }
    }

    Behavior on color {
        ColorAnimation {
            duration: M3Theme.animNormal
        }
    }
}
