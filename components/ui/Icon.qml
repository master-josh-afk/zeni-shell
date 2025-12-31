import QtQuick
import "../theme"

// ============================================================================
// Icon - Simple wrapper for Material Symbols icons
// ============================================================================
// A convenient component for displaying Material Symbols icons with
// consistent styling and easy customization.
//
// Usage:
//   Icon {
//       name: "settings"
//       size: 24
//       color: M3Theme.m3Primary
//   }
// ============================================================================

Text {
    id: icon

    // ========================================
    // Public Properties
    // ========================================

    // Material Symbol icon name (required)
    property string name: ""

    // Icon size in pixels
    property int size: 24

    // Icon color (defaults to onSurfaceVariant)
    property color iconColor: M3Theme.m3OnSurfaceVariant

    // Icon weight (100-700, only works with variable font)
    property int weight: 400

    // Filled variant (only works with variable font)
    property bool filled: false

    // Optical size (20, 24, 40, 48)
    property int opticalSize: 24

    // ========================================
    // Text Configuration
    // ========================================

    text: name
    font.family: theme.iconFont
    font.pixelSize: size
    color: iconColor

    // For variable font support (if available)
    // font.weight: weight
    // font.styleName: filled ? "Filled" : "Outlined"

    // Ensure proper rendering
    renderType: Text.NativeRendering
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter

    // ========================================
    // Animations
    // ========================================

    Behavior on color {
        ColorAnimation {
            duration: M3Theme.animNormal
        }
    }

    Behavior on font.pixelSize {
        NumberAnimation {
            duration: M3Theme.animNormal
            easing.type: Easing.OutCubic
        }
    }
}
