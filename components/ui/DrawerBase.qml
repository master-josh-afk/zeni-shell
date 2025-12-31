import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../theme"

// ============================================================================
// DrawerBase - Reusable base component for side-sliding drawer panels
// ============================================================================
// A Material 3 styled drawer that slides in from screen edges.
// Provides entrance/exit animations, backdrop, and flexible positioning.
//
// Usage:
//   DrawerBase {
//       id: myDrawer
//       screen: Quickshell.screens[0]
//       drawerWidth: 360
//       edge: "right"  // "left" or "right"
//
//       content: ColumnLayout {
//           // Your drawer content here
//       }
//   }
// ============================================================================

PanelWindow {
    id: drawer

    // ========================================
    // Public Properties
    // ========================================

    // Control visibility with animations
    property bool isOpen: false

    // Screen to display on (required)
    required property var screen

    // Drawer dimensions
    property int drawerWidth: 360
    property int drawerHeight: 0  // 0 = full height

    // Edge: "left" or "right"
    property string edge: "right"

    // Visual customization
    property int radius: 28
    property color backgroundColor: M3Theme.m3SurfaceContainer
    property color borderColor: M3Theme.m3OutlineVariant
    property int borderWidth: 1

    // Header configuration
    property bool showHeader: true
    property int headerHeight: 64
    property string headerTitle: "Drawer"
    property string headerIcon: ""

    // Animation properties
    property int animationDuration: 300

    // Backdrop (scrim) properties
    property bool showBackdrop: true
    property color backdropColor: Qt.rgba(0, 0, 0, 0.4)

    // Content margins
    property int contentMargins: 0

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

    readonly property bool isLeft: edge === "left"
    readonly property bool isRight: edge === "right"

    // Slide offset for animation
    property real slideOffset: isOpen ? 0 : drawerWidth

    // ========================================
    // Window Configuration
    // ========================================

    visible: isOpen || slideAnimation.running

    anchors {
        top: true
        bottom: true
        left: isLeft
        right: isRight
    }

    implicitWidth: drawerWidth

    exclusionMode: ExclusionMode.Ignore
    focusable: true
    color: "transparent"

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

    // Backdrop/Scrim (click to close)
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
            onClicked: drawer.close()
        }
    }

    // Main drawer container
    Rectangle {
        id: drawerContainer

        width: drawerWidth
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        // Position based on edge
        x: isLeft ? -slideOffset : parent.width - drawerWidth + slideOffset

        color: backgroundColor
        radius: isLeft ? Qt.vector4d(0, radius, radius, 0) : Qt.vector4d(radius, 0, 0, radius)

        // We can't use vector4d for radius in Rectangle, so use clip with overlay
        clip: true

        // Left edge - round right corners
        Rectangle {
            visible: isLeft
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: radius
            color: parent.color
        }

        // Right edge - round left corners
        Rectangle {
            visible: isRight
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: radius
            color: parent.color
        }

        // Border on the open side
        Rectangle {
            visible: borderWidth > 0
            width: borderWidth
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: isRight ? parent.left : undefined
            anchors.right: isLeft ? parent.right : undefined
            color: borderColor
        }

        // Optional header
        Rectangle {
            id: headerBar
            visible: showHeader
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: showHeader ? headerHeight : 0

            color: M3Theme.m3SurfaceContainerHigh

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 12
                spacing: 16

                // Close button (if on left edge, put at start)
                Rectangle {
                    visible: isLeft
                    width: 40
                    height: 40
                    radius: 20
                    color: closeLeftMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: closeLeftMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: drawer.close()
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
                    font.pixelSize: 20
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurface
                    elide: Text.ElideRight
                }

                // Close button (if on right edge, put at end)
                Rectangle {
                    visible: isRight
                    width: 40
                    height: 40
                    radius: 20
                    color: closeRightMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: closeRightMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: drawer.close()
                    }
                }
            }

            // Header bottom border
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: M3Theme.m3OutlineVariant
                opacity: 0.5
            }
        }

        // Content loader
        Loader {
            id: contentLoader
            anchors.top: showHeader ? headerBar.bottom : parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: contentMargins
        }
    }
}
