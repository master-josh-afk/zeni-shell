import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../theme"

// ============================================================================
// OverlayBase - Reusable base component for fullscreen overlay panels
// ============================================================================
// A Material 3 styled overlay that slides in from screen edges.
// Typically used for fullscreen or large panels like wallpaper pickers.
//
// Usage:
//   OverlayBase {
//       id: myOverlay
//       screen: Quickshell.screens[0]
//       overlayHeight: 500
//       edge: "bottom"  // "top" or "bottom"
//
//       content: ColumnLayout {
//           // Your overlay content here
//       }
//   }
// ============================================================================

PanelWindow {
    id: overlay

    // ========================================
    // Public Properties
    // ========================================

    // Control visibility with animations
    property bool isOpen: false

    // Screen to display on (required)
    required property var screen

    // Overlay dimensions (only height/width for the sliding dimension)
    property int overlayHeight: 400  // Used when edge is top/bottom
    property int overlayWidth: 500   // Used when edge is left/right

    // Edge: "top", "bottom", "left", "right"
    property string edge: "bottom"

    // Visual customization
    property int radius: 28
    property color backgroundColor: M3Theme.m3SurfaceContainer
    property color borderColor: M3Theme.m3OutlineVariant
    property int borderWidth: 1

    // Header configuration
    property bool showHeader: true
    property int headerHeight: 64
    property string headerTitle: "Overlay"
    property string headerIcon: ""

    // Animation properties
    property int animationDuration: 350

    // Backdrop (scrim) properties
    property bool showBackdrop: true
    property color backdropColor: Qt.rgba(0, 0, 0, 0.5)

    // Handle bar for drag hint
    property bool showHandle: true

    // Content margins
    property int contentMargins: 0
    property int contentPadding: 20

    // Content component
    property alias content: contentLoader.sourceComponent
    property alias contentItem: contentLoader.item

    // ========================================
    // Signals
    // ========================================

    signal opened
    signal closed
    signal aboutToOpen
    signal aboutToClose

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool isTop: edge === "top"
    readonly property bool isBottom: edge === "bottom"
    readonly property bool isLeft: edge === "left"
    readonly property bool isRight: edge === "right"
    readonly property bool isVertical: isTop || isBottom
    readonly property bool isHorizontal: isLeft || isRight

    // Slide offset for animation
    property real slideOffset: isOpen ? 0 : (isVertical ? overlayHeight : overlayWidth)

    // ========================================
    // Window Configuration
    // ========================================

    visible: isOpen || slideAnimation.running

    anchors {
        top: isTop || isHorizontal
        bottom: isBottom || isHorizontal
        left: isLeft || isVertical
        right: isRight || isVertical
    }

    implicitHeight: isVertical ? overlayHeight : undefined
    implicitWidth: isHorizontal ? overlayWidth : undefined

    exclusionMode: ExclusionMode.Ignore
    focusable: true
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "overlay"

    // ========================================
    // Public Methods
    // ========================================

    function open() {
        if (!isOpen) {
            aboutToOpen();
            isOpen = true;
            opened();
        }
    }

    function close() {
        if (isOpen) {
            aboutToClose();
            isOpen = false;
            closed();
        }
    }

    function toggle() {
        if (isOpen)
            close();
        else
            open();
    }

    // ========================================
    // Animation
    // ========================================

    Behavior on slideOffset {
        id: slideAnimation
        NumberAnimation {
            duration: animationDuration
            easing.type: Easing.OutCubic
        }
    }

    // ========================================
    // Visual Content
    // ========================================

    // Full container with backdrop
    Item {
        anchors.fill: parent

        // Backdrop/Scrim
        Rectangle {
            id: backdrop
            visible: showBackdrop
            anchors.fill: parent
            color: backdropColor
            opacity: isOpen ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: animationDuration
                    easing.type: Easing.OutCubic
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: overlay.close()
            }
        }

        // Main overlay container
        Rectangle {
            id: overlayContainer

            // Positioning based on edge
            width: isVertical ? parent.width : overlayWidth
            height: isHorizontal ? parent.height : overlayHeight

            x: {
                if (isLeft)
                    return -slideOffset;
                if (isRight)
                    return parent.width - overlayWidth + slideOffset;
                return 0;
            }

            y: {
                if (isTop)
                    return -slideOffset;
                if (isBottom)
                    return parent.height - overlayHeight + slideOffset;
                return 0;
            }

            color: backgroundColor

            // Rounded corners based on edge
            radius: overlay.radius

            // Square off the edge that touches screen
            Rectangle {
                visible: isBottom
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: radius
                color: parent.color
            }

            Rectangle {
                visible: isTop
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: radius
                color: parent.color
            }

            Rectangle {
                visible: isLeft
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: radius
                color: parent.color
            }

            Rectangle {
                visible: isRight
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: radius
                color: parent.color
            }

            // Border on the open edge
            Rectangle {
                visible: borderWidth > 0 && isBottom
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: borderWidth
                color: borderColor
            }

            Rectangle {
                visible: borderWidth > 0 && isTop
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: borderWidth
                color: borderColor
            }

            Rectangle {
                visible: borderWidth > 0 && isLeft
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: borderWidth
                color: borderColor
            }

            Rectangle {
                visible: borderWidth > 0 && isRight
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: borderWidth
                color: borderColor
            }

            // Drag handle (for bottom overlays)
            Rectangle {
                id: handle
                visible: showHandle && isBottom
                anchors.top: parent.top
                anchors.topMargin: 12
                anchors.horizontalCenter: parent.horizontalCenter
                width: 40
                height: 4
                radius: 2
                color: M3Theme.m3OnSurfaceVariant
                opacity: 0.4
            }

            // Optional header
            Rectangle {
                id: headerBar
                visible: showHeader
                anchors.top: showHandle && isBottom ? handle.bottom : parent.top
                anchors.topMargin: showHandle && isBottom ? 12 : 0
                anchors.left: parent.left
                anchors.right: parent.right
                height: showHeader ? headerHeight : 0

                color: "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: contentPadding
                    anchors.rightMargin: contentPadding
                    spacing: 16

                    // Close button
                    Rectangle {
                        width: 40
                        height: 40
                        radius: 20
                        color: closeMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "close"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 24
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        MouseArea {
                            id: closeMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: overlay.close()
                        }
                    }

                    // Icon
                    Text {
                        visible: headerIcon !== ""
                        text: headerIcon
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: M3Theme.m3Primary
                    }

                    // Title
                    Text {
                        Layout.fillWidth: true
                        text: headerTitle
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 22
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                        elide: Text.ElideRight
                    }
                }

                // Header bottom border
                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 1
                    color: M3Theme.m3OutlineVariant
                    opacity: 0.3
                }
            }

            // Content loader
            Loader {
                id: contentLoader
                anchors.top: showHeader ? headerBar.bottom : (showHandle && isBottom ? handle.bottom : parent.top)
                anchors.topMargin: showHeader ? 0 : (showHandle && isBottom ? 12 : 0)
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: contentMargins
                anchors.rightMargin: contentMargins
                anchors.bottomMargin: contentMargins
            }
        }
    }
}
