import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../theme"

// ============================================================================
// PanelBase - Reusable base component for panel windows (bars, docks)
// ============================================================================
// A Material 3 styled panel window that anchors to screen edges.
// Provides theming, common panel functionality, and flexible positioning.
//
// Usage:
//   PanelBase {
//       id: myBar
//       screen: modelData
//       panelHeight: 40
//       position: "top"  // "top", "bottom", "left", "right"
//       style: "pill"    // "full", "pill", "floating"
//
//       content: RowLayout {
//           // Your panel content here
//       }
//   }
// ============================================================================

PanelWindow {
    id: panel

    // ========================================
    // Public Properties
    // ========================================

    // Screen to display on (required)
    required property var screen

    // Panel dimensions
    property int panelHeight: 36
    property int panelWidth: 0  // 0 = auto (full width/height based on anchors)

    // Position: "top", "bottom", "left", "right"
    property string position: "top"

    // Style: "full", "pill", "floating"
    property string style: "full"

    // Margins from screen edge
    property int edgeMargin: 6
    property int sideMargin: 8

    // Visual customization
    property int radius: style === "full" ? 0 : 18
    property color backgroundColor: M3Theme.m3SurfaceContainerHigh
    property color borderColor: M3Theme.m3OutlineVariant
    property int borderWidth: style === "full" ? 0 : 1

    // Shadow properties (for pill/floating styles)
    property bool showShadow: style !== "full"
    property color shadowColor: Qt.rgba(0, 0, 0, 0.15)
    property int shadowOffset: 2

    // Exclusion zone behavior
    property bool reserveSpace: true

    // Make panel focusable (for keyboard input)
    property bool panelFocusable: false

    // Content component
    property alias content: contentLoader.sourceComponent
    property alias contentItem: contentLoader.item

    // Content margins inside the panel
    property int contentMargins: 12

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool isHorizontal: position === "top" || position === "bottom"
    readonly property bool isVertical: position === "left" || position === "right"
    readonly property bool isFull: style === "full"
    readonly property bool isPill: style === "pill"
    readonly property bool isFloating: style === "floating"

    // ========================================
    // Window Configuration
    // ========================================

    // Screen assignment
    // screen is set by required property

    // Panel anchors based on position
    anchors {
        top: position === "top" || isVertical
        bottom: position === "bottom" || isVertical
        left: position === "left" || isHorizontal
        right: position === "right" || isHorizontal
    }

    // Panel sizing
    implicitHeight: isHorizontal ? panelHeight : (panelWidth > 0 ? panelWidth : undefined)
    implicitWidth: isVertical ? panelHeight : (panelWidth > 0 ? panelWidth : undefined)

    // Margins
    margins {
        top: (position === "top" && !isFull) ? edgeMargin : 0
        bottom: (position === "bottom" && !isFull) ? edgeMargin : 0
        left: (position === "left" && !isFull) ? edgeMargin : (isHorizontal && !isFull ? sideMargin : 0)
        right: (position === "right" && !isFull) ? edgeMargin : (isHorizontal && !isFull ? sideMargin : 0)
    }

    // Exclusion mode
    exclusionMode: reserveSpace ? ExclusionMode.Normal : ExclusionMode.Ignore

    // Focusable
    focusable: panelFocusable

    // Transparent background (we draw our own)
    color: "transparent"

    // ========================================
    // Visual Content
    // ========================================

    // Shadow layer (for pill/floating styles)
    Rectangle {
        id: shadowRect
        visible: showShadow
        anchors.fill: backgroundRect
        anchors.topMargin: shadowOffset
        radius: panel.radius
        color: shadowColor
        z: -1
    }

    // Main background
    Rectangle {
        id: backgroundRect
        anchors.fill: parent

        color: backgroundColor
        radius: panel.radius
        border.color: borderColor
        border.width: borderWidth

        // Content loader
        Loader {
            id: contentLoader
            anchors.fill: parent
            anchors.leftMargin: contentMargins
            anchors.rightMargin: contentMargins
            anchors.topMargin: isHorizontal ? 0 : contentMargins
            anchors.bottomMargin: isHorizontal ? 0 : contentMargins
        }
    }
}
