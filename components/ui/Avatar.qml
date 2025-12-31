import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// Avatar - Material 3 styled avatar component
// ============================================================================
// A circular component for displaying user profile images or initials.
//
// Usage:
//   Avatar {
//       source: "path/to/image.jpg"
//       size: 40
//   }
//
//   // With initials fallback
//   Avatar {
//       name: "John Doe"  // Shows "JD" if no image
//       size: 48
//   }
//
//   // With icon fallback
//   Avatar {
//       icon: "person"
//       size: 56
//   }
// ============================================================================

Rectangle {
    id: avatar

    // ========================================
    // Public Properties
    // ========================================

    // Image source (URL or local path)
    property string source: ""

    // Name for generating initials (fallback)
    property string name: ""

    // Icon fallback (Material Symbol)
    property string icon: "person"

    // Avatar size
    property int size: 40

    // Custom colors
    property color backgroundColor: M3Theme.m3PrimaryContainer
    property color textColor: M3Theme.m3OnPrimaryContainer
    property color borderColor: "transparent"
    property int borderWidth: 0

    // Show online/offline status indicator
    property bool showStatus: false
    property bool online: false

    // ========================================
    // Signals
    // ========================================

    signal clicked

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool hasImage: source !== ""
    readonly property bool hasName: name !== ""
    readonly property string initials: {
        if (!hasName)
            return "";
        var parts = name.trim().split(" ");
        if (parts.length >= 2) {
            return (parts[0].charAt(0) + parts[parts.length - 1].charAt(0)).toUpperCase();
        } else if (parts.length === 1 && parts[0].length > 0) {
            return parts[0].charAt(0).toUpperCase();
        }
        return "";
    }

    readonly property int fontSize: Math.round(size * 0.4)
    readonly property int iconSize: Math.round(size * 0.55)
    readonly property int statusSize: Math.round(size * 0.25)

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: size
    implicitHeight: size

    radius: size / 2
    color: hasImage ? "transparent" : backgroundColor

    border.color: borderColor
    border.width: borderWidth

    clip: true

    // ========================================
    // Image Content
    // ========================================

    Image {
        id: avatarImage
        anchors.fill: parent
        visible: hasImage && status === Image.Ready
        source: avatar.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: true

        // Smooth scaling
        smooth: true
        mipmap: true

        // Circular clip using layer
        layer.enabled: true
        layer.effect:
        // Simple mask - the parent clip handles the circle
        Item {}
    }

    // Loading placeholder
    Rectangle {
        anchors.fill: parent
        visible: hasImage && avatarImage.status === Image.Loading
        color: M3Theme.m3SurfaceContainerHighest
        radius: parent.radius

        Text {
            anchors.centerIn: parent
            text: "hourglass_empty"
            font.family: "Material Symbols Outlined"
            font.pixelSize: iconSize
            color: M3Theme.m3OnSurfaceVariant
            opacity: 0.5

            RotationAnimation on rotation {
                running: avatarImage.status === Image.Loading
                from: 0
                to: 360
                duration: 2000
                loops: Animation.Infinite
            }
        }
    }

    // ========================================
    // Fallback Content (Initials or Icon)
    // ========================================

    // Initials
    Text {
        anchors.centerIn: parent
        visible: !hasImage && hasName && initials !== ""
        text: initials
        font.family: M3Theme.fontFamily
        font.pixelSize: fontSize
        font.weight: Font.Medium
        color: textColor
    }

    // Icon fallback
    Text {
        anchors.centerIn: parent
        visible: !hasImage && !hasName
        text: icon
        font.family: "Material Symbols Outlined"
        font.pixelSize: iconSize
        color: textColor
    }

    // ========================================
    // Status Indicator
    // ========================================

    Rectangle {
        id: statusIndicator
        visible: showStatus
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: size * 0.02
        anchors.bottomMargin: size * 0.02

        width: statusSize
        height: statusSize
        radius: statusSize / 2

        color: online ? M3Theme.m3Success || "#4CAF50" : M3Theme.m3Outline
        border.width: 2
        border.color: M3Theme.m3Surface

        Behavior on color {
            ColorAnimation {
                duration: M3Theme.animMedium
            }
        }
    }

    // ========================================
    // Hover Effect
    // ========================================

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: M3Theme.m3OnSurface
        opacity: mouseArea.containsMouse ? 0.08 : 0
        visible: mouseArea.enabled

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animNormal
            }
        }
    }

    // ========================================
    // Interaction
    // ========================================

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        enabled: avatar.enabled

        onClicked: avatar.clicked()
    }
}
