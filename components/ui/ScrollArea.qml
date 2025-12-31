import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"

// ============================================================================
// ScrollArea - Material 3 styled scrollable container
// ============================================================================
// A scrollable container with styled scrollbars following M3 guidelines.
//
// Usage:
//   ScrollArea {
//       width: 300
//       height: 400
//
//       ColumnLayout {
//           width: parent.width
//           // Your scrollable content here
//       }
//   }z
//
//   // Horizontal scrolling
//   ScrollArea {
//       orientation: Qt.Horizontal
//       Row {
//           // Horizontal content
//       }
//   }
// ============================================================================

Flickable {
    id: scrollArea

    // ========================================
    // Public Properties
    // ========================================

    // Scrollbar visibility: "auto", "always", "never"
    property string scrollbarPolicy: "auto"

    // Show horizontal scrollbar
    property bool horizontalScrollbar: false

    // Scrollbar styling
    property int scrollbarWidth: 6
    property int scrollbarRadius: scrollbarWidth / 2
    property color scrollbarColor: M3Theme.m3OnSurfaceVariant
    property color scrollbarTrackColor: "transparent"
    property real scrollbarOpacity: 0.5

    // Content padding
    property int contentPadding: 0

    // Fade edges when content is scrollable
    property bool fadeEdges: false
    property int fadeSize: 32

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool canScrollVertical: contentHeight > height
    readonly property bool canScrollHorizontal: contentWidth > width
    readonly property bool isScrolling: verticalVelocity !== 0 || horizontalVelocity !== 0
    readonly property bool showVerticalScrollbar: {
        if (scrollbarPolicy === "always")
            return true;
        if (scrollbarPolicy === "never")
            return false;
        return canScrollVertical;
    }
    readonly property bool showHorizontalScrollbar: {
        if (!horizontalScrollbar)
            return false;
        if (scrollbarPolicy === "always")
            return true;
        if (scrollbarPolicy === "never")
            return false;
        return canScrollHorizontal;
    }

    // ========================================
    // Flickable Configuration
    // ========================================

    clip: true
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: horizontalScrollbar ? Flickable.AutoFlickDirection : Flickable.VerticalFlick

    // Smooth scrolling
    maximumFlickVelocity: 2000
    flickDeceleration: 1500

    // Content margins
    leftMargin: contentPadding
    rightMargin: contentPadding + (showVerticalScrollbar ? scrollbarWidth + 4 : 0)
    topMargin: contentPadding
    bottomMargin: contentPadding + (showHorizontalScrollbar ? scrollbarWidth + 4 : 0)

    // ========================================
    // Scroll to functions
    // ========================================

    function scrollToTop() {
        contentY = 0;
    }

    function scrollToBottom() {
        contentY = contentHeight - height;
    }

    function scrollToPosition(y) {
        contentY = Math.max(0, Math.min(y, contentHeight - height));
    }

    // ========================================
    // Vertical Scrollbar
    // ========================================

    Rectangle {
        id: verticalScrollbar
        visible: showVerticalScrollbar

        anchors.right: parent.right
        anchors.rightMargin: 2
        anchors.top: parent.top
        anchors.topMargin: 2
        anchors.bottom: parent.bottom
        anchors.bottomMargin: showHorizontalScrollbar ? scrollbarWidth + 6 : 2

        width: scrollbarWidth
        radius: scrollbarRadius
        color: scrollbarTrackColor

        // Scrollbar handle
        Rectangle {
            id: verticalHandle

            property real handleRatio: scrollArea.height / scrollArea.contentHeight
            property real handleSize: Math.max(30, parent.height * handleRatio)
            property real handlePosition: (scrollArea.contentY / (scrollArea.contentHeight - scrollArea.height)) * (parent.height - handleSize)

            x: 0
            y: Math.max(0, Math.min(handlePosition, parent.height - height))
            width: parent.width
            height: handleSize

            radius: scrollbarRadius
            color: scrollbarColor
            opacity: scrollArea.moving || verticalScrollbarMA.containsMouse ? scrollbarOpacity + 0.3 : scrollbarOpacity

            Behavior on opacity {
                NumberAnimation {
                    duration: M3Theme.animNormal
                }
            }
        }

        // Scrollbar interaction
        MouseArea {
            id: verticalScrollbarMA
            anchors.fill: parent
            hoverEnabled: true

            onPressed: function (mouse) {
                var targetY = (mouse.y / parent.height) * scrollArea.contentHeight;
                scrollArea.contentY = Math.max(0, Math.min(targetY - scrollArea.height / 2, scrollArea.contentHeight - scrollArea.height));
            }

            onPositionChanged: function (mouse) {
                if (pressed) {
                    var targetY = (mouse.y / parent.height) * scrollArea.contentHeight;
                    scrollArea.contentY = Math.max(0, Math.min(targetY - scrollArea.height / 2, scrollArea.contentHeight - scrollArea.height));
                }
            }
        }
    }

    // ========================================
    // Horizontal Scrollbar
    // ========================================

    Rectangle {
        id: horizontalScrollbar
        visible: showHorizontalScrollbar

        anchors.bottom: parent.bottom
        anchors.bottomMargin: 2
        anchors.left: parent.left
        anchors.leftMargin: 2
        anchors.right: parent.right
        anchors.rightMargin: showVerticalScrollbar ? scrollbarWidth + 6 : 2

        height: scrollbarWidth
        radius: scrollbarRadius
        color: scrollbarTrackColor

        // Scrollbar handle
        Rectangle {
            id: horizontalHandle

            property real handleRatio: scrollArea.width / scrollArea.contentWidth
            property real handleSize: Math.max(30, parent.width * handleRatio)
            property real handlePosition: (scrollArea.contentX / (scrollArea.contentWidth - scrollArea.width)) * (parent.width - handleSize)

            x: Math.max(0, Math.min(handlePosition, parent.width - width))
            y: 0
            width: handleSize
            height: parent.height

            radius: scrollbarRadius
            color: scrollbarColor
            opacity: scrollArea.moving || horizontalScrollbarMA.containsMouse ? scrollbarOpacity + 0.3 : scrollbarOpacity

            Behavior on opacity {
                NumberAnimation {
                    duration: M3Theme.animNormal
                }
            }
        }

        // Scrollbar interaction
        MouseArea {
            id: horizontalScrollbarMA
            anchors.fill: parent
            hoverEnabled: true

            onPressed: function (mouse) {
                var targetX = (mouse.x / parent.width) * scrollArea.contentWidth;
                scrollArea.contentX = Math.max(0, Math.min(targetX - scrollArea.width / 2, scrollArea.contentWidth - scrollArea.width));
            }

            onPositionChanged: function (mouse) {
                if (pressed) {
                    var targetX = (mouse.x / parent.width) * scrollArea.contentWidth;
                    scrollArea.contentX = Math.max(0, Math.min(targetX - scrollArea.width / 2, scrollArea.contentWidth - scrollArea.width));
                }
            }
        }
    }

    // ========================================
    // Fade Edges (optional)
    // ========================================

    // Top fade
    Rectangle {
        visible: fadeEdges && scrollArea.contentY > 0
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: fadeSize
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: M3Theme.m3Surface
            }
            GradientStop {
                position: 1.0
                color: "transparent"
            }
        }
        z: 10
    }

    // Bottom fade
    Rectangle {
        visible: fadeEdges && scrollArea.contentY < (scrollArea.contentHeight - scrollArea.height - 1)
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: fadeSize
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: "transparent"
            }
            GradientStop {
                position: 1.0
                color: M3Theme.m3Surface
            }
        }
        z: 10
    }

    // ========================================
    // Mouse Wheel Support
    // ========================================

    WheelHandler {
        id: wheelHandler
        target: scrollArea
        orientation: Qt.Vertical
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    }
}
