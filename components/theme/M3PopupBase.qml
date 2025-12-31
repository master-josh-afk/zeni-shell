import QtQuick
import QtQuick.Layouts
import "../theme"

// Material 3 Popup Base Component
// Provides the common frame, background, and animation for popups.
Rectangle {
    id: popupBase

    // Default size, can be overridden
    width: 300
    height: 400

    // Style properties from M3Theme
    color: M3Theme.m3SurfaceContainer
    radius: 28
    border.color: M3Theme.m3OutlineVariant
    border.width: 1

    // Custom content goes here
    property alias content: contentLoader.sourceComponent

    // Property to control visibility and trigger animations
    property bool isOpen: false

    // Entrance/Exit animation
    opacity: isOpen ? 1 : 0
    scale: isOpen ? 1 : 0.95
    transformOrigin: Item.Top // Or customize as needed

    Behavior on opacity {
        NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic }
    }

    Behavior on scale {
        NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic }
    }

    // Loader for the custom content
    Loader {
        id: contentLoader
        anchors.fill: parent
        anchors.margins: 16 // Default margin, can be adjusted
    }
}
