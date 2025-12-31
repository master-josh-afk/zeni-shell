import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../theme"

// ============================================================================
// FloatingWindowBase - Reusable base component for floating windows
// ============================================================================
// A Material 3 styled floating window (standard OS window).
// Provides entrance/exit animations, theming, and common window functionality.
//
// Usage:
//   FloatingWindowBase {
//       id: myWindow
//       windowWidth: 600
//       windowHeight: 400
//       windowTitle: "My Window"
//
//       content: ColumnLayout {
//           // Your window content here
//       }
//   }
// ============================================================================

FloatingWindow {
    id: floatingWindow

    // ========================================
    // Public Properties
    // ========================================

    // Control visibility with animations
    property bool isOpen: false

    // Window dimensions
    property int windowWidth: 600
    property int windowHeight: 400
    property int minWidth: 200
    property int minHeight: 150
    property int maxWidth: 0  // 0 = no limit
    property int maxHeight: 0 // 0 = no limit

    // Window title
    property string windowTitle: "Window"

    // Content margins inside the window
    property int contentMargins: 0

    // Visual customization
    property int radius: 16
    property color backgroundColor: M3Theme.m3Surface
    property color borderColor: M3Theme.m3OutlineVariant
    property int borderWidth: 1

    // Animation properties
    property int animationDuration: 250

    // Header configuration
    property bool showHeader: true
    property int headerHeight: 48
    property string headerIcon: ""
    property color headerColor: M3Theme.m3SurfaceContainer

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
    signal closeRequested

    // ========================================
    // Window Configuration
    // ========================================

    visible: isOpen
    width: windowWidth
    height: windowHeight
    title: windowTitle

    minimumSize: Qt.size(minWidth, minHeight)
    maximumSize: maxWidth > 0 && maxHeight > 0 ? Qt.size(maxWidth, maxHeight) : Qt.size(16777215, 16777215)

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
    // Visual Content
    // ========================================

    Rectangle {
        id: windowBackground
        anchors.fill: parent

        color: backgroundColor
        radius: floatingWindow.radius
        border.color: borderColor
        border.width: borderWidth

        // Clip content to rounded corners
        clip: true

        opacity: floatingWindow.isOpen ? 1 : 0
        scale: floatingWindow.isOpen ? 1 : 0.9

        Behavior on opacity {
            NumberAnimation {
                duration: animationDuration
                easing.type: Easing.OutCubic
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: animationDuration
                easing.type: Easing.OutCubic
            }
        }

        // Optional header bar
        Rectangle {
            id: headerBar
            visible: showHeader
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: showHeader ? headerHeight : 0

            color: headerColor
            radius: floatingWindow.radius

            // Square off bottom corners
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: floatingWindow.radius
                color: parent.color
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 8
                spacing: 12

                // Icon
                Text {
                    visible: headerIcon !== ""
                    text: headerIcon
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 22
                    color: M3Theme.m3Primary
                }

                // Title
                Text {
                    Layout.fillWidth: true
                    text: windowTitle
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurface
                    elide: Text.ElideRight
                }

                // Close button
                Rectangle {
                    width: 32
                    height: 32
                    radius: 16
                    color: closeButtonMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: closeButtonMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            closeRequested();
                            floatingWindow.close();
                        }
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
