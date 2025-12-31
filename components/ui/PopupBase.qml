import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../theme"
import "../../service" as Service

// ============================================================================
// PopupBase - Reusable base component for popup windows
// ============================================================================
// A Material 3 styled popup window that anchors to a parent window/item.
// Provides entrance/exit animations, theming, and proper Wayland popup behavior.
//
// Usage:
//   PopupBase {
//       id: myPopup
//       barWindow: barWindow
//       anchorItem: someButton
//       popupWidth: 320
//       popupHeight: 260
//
//       content: ColumnLayout {
//           anchors.fill: parent
//           spacing: 20
//           // Your popup content here
//       }
//   }
// ============================================================================

PopupWindow {
    id: popup

    // ========================================
    // Public Properties
    // ========================================

    // Control visibility with animations
    property bool isOpen: false

    // The parent bar window (matches current popup naming)
    property var barWindow: null

    // The item to anchor the popup to
    property var anchorItem: null

    // Popup dimensions
    property int popupWidth: 320
    property int popupHeight: 400

    // Anchor configuration
    property int anchorEdge: Edges.Bottom
    property int popupGravity: Edges.Bottom
    property int adjustmentMode: PopupAdjustment.Slide | PopupAdjustment.Flip

    // Margin from the anchor point
    property int anchorMargin: 8

    // Content margins inside the popup
    property int contentMargins: 20

    // Visual customization
    property int radius: 28
    property color backgroundColor: M3Theme.m3SurfaceContainer
    property color borderColor: M3Theme.m3OutlineVariant
    property int borderWidth: 1

    // Animation properties
    property int animationDuration: 200
    property int scaleOrigin: Item.Top

    // Content component - use this to define popup content
    property alias content: contentLoader.sourceComponent
    property alias contentItem: contentLoader.item

    // ========================================
    // Signals (prefixed to avoid conflict with PopupWindow signals)
    // ========================================

    signal popupOpened
    signal popupClosed
    signal popupAboutToOpen
    signal popupAboutToClose

    // ========================================
    // Window Configuration
    // ========================================

    visible: isOpen
    implicitWidth: popupWidth
    implicitHeight: popupHeight + anchorMargin
    color: "transparent"

    anchor {
        window: barWindow
        item: anchorItem
        edges: anchorEdge
        gravity: popupGravity
        adjustment: adjustmentMode
    }

    // ========================================
    // Public Methods
    // ========================================

    function open() {
        if (!isOpen) {
            popupAboutToOpen();
            isOpen = true;
            popupOpened();
        }
    }

    function close() {
        if (isOpen) {
            popupAboutToClose();
            isOpen = false;
            popupClosed();
        }
    }

    function toggle() {
        if (isOpen)
            close();
        else
            open();
    }

    // ========================================
    // Visual Content
    // ========================================

    // Main popup background
    Rectangle {
        id: popupContent
        anchors.fill: parent
        anchors.topMargin: popup.anchorEdge === Edges.Bottom ? popup.anchorMargin : 0
        anchors.bottomMargin: popup.anchorEdge === Edges.Top ? popup.anchorMargin : 0
        anchors.leftMargin: popup.anchorEdge === Edges.Right ? popup.anchorMargin : 0
        anchors.rightMargin: popup.anchorEdge === Edges.Left ? popup.anchorMargin : 0

        color: popup.backgroundColor
        radius: popup.radius
        border.color: popup.borderColor
        border.width: popup.borderWidth

        // Entrance/exit animations - matches current popups exactly
        opacity: popup.isOpen ? 1 : 0
        scale: popup.isOpen ? 1 : 0.95
        transformOrigin: popup.scaleOrigin

        Behavior on opacity {
            NumberAnimation {
                duration: popup.animationDuration
                easing.type: Easing.OutCubic
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: popup.animationDuration
                easing.type: Easing.OutCubic
            }
        }

        // Content loader
        Loader {
            id: contentLoader
            anchors.fill: parent
            anchors.margins: popup.contentMargins
        }
    }
}
