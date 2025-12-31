import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// ListItem - Material 3 styled list item component
// ============================================================================
// A versatile list item component for displaying content in lists.
//
// Usage:
//   ListItem {
//       title: "List Item Title"
//       subtitle: "Supporting text"
//       leadingIcon: "person"
//       onClicked: console.log("Clicked!")
//   }
//
//   // With trailing content
//   ListItem {
//       title: "Settings"
//       leadingIcon: "settings"
//       trailingContent: Switch { checked: true }
//   }
// ============================================================================

Rectangle {
    id: listItem

    // ========================================
    // Public Properties
    // ========================================

    // Text content
    property string title: ""
    property string subtitle: ""
    property string overline: ""

    // Leading content (icon or image)
    property string leadingIcon: ""
    property string leadingImageSource: ""
    property bool leadingIconFilled: false

    // Trailing content
    property string trailingIcon: ""
    property string trailingText: ""
    property Component trailingContent: null

    // Size variants: "one-line", "two-line", "three-line"
    property string lines: subtitle !== "" ? "two-line" : "one-line"

    // State
    property bool enabled: true
    property bool selected: false
    property bool showDivider: false

    // Interaction
    property bool clickable: true

    // Custom leading/trailing sizes
    property int leadingSize: 24
    property int avatarSize: 40

    // Use avatar style for leading (circular background)
    property bool leadingAvatar: false
    property color avatarColor: M3Theme.m3PrimaryContainer

    // ========================================
    // Signals
    // ========================================

    signal clicked
    signal pressed
    signal released
    signal trailingClicked

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool hasLeading: leadingIcon !== "" || leadingImageSource !== ""
    readonly property bool hasTrailing: trailingIcon !== "" || trailingText !== "" || trailingContent !== null
    readonly property bool hasSubtitle: subtitle !== ""
    readonly property bool hasOverline: overline !== ""

    readonly property int itemHeight: {
        switch (lines) {
        case "three-line":
            return 88;
        case "two-line":
            return 72;
        default:
            return 56;
        }
    }

    // Colors
    readonly property color backgroundColor: {
        if (selected)
            return M3Theme.m3SecondaryContainer;
        if (mouseArea.pressed && clickable)
            return M3Theme.m3SurfaceContainerHighest;
        if (mouseArea.containsMouse && clickable)
            return M3Theme.m3SurfaceContainerHigh;
        return "transparent";
    }

    readonly property color titleColor: enabled ? M3Theme.m3OnSurface : M3Theme.m3OnSurfaceVariant
    readonly property color subtitleColor: enabled ? M3Theme.m3OnSurfaceVariant : M3Theme.m3Outline
    readonly property color iconColor: enabled ? M3Theme.m3OnSurfaceVariant : M3Theme.m3Outline

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: 360
    implicitHeight: itemHeight

    color: backgroundColor
    radius: 0

    opacity: enabled ? 1 : 0.6

    Behavior on color {
        ColorAnimation {
            duration: M3Theme.animNormal
        }
    }

    // ========================================
    // Content Layout
    // ========================================

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 16

        // Leading content (icon/avatar/image)
        Item {
            visible: hasLeading
            Layout.preferredWidth: leadingAvatar ? avatarSize : leadingSize
            Layout.preferredHeight: leadingAvatar ? avatarSize : leadingSize
            Layout.alignment: Qt.AlignVCenter

            // Avatar background
            Rectangle {
                visible: leadingAvatar
                anchors.fill: parent
                radius: width / 2
                color: avatarColor

                Text {
                    anchors.centerIn: parent
                    text: leadingIcon
                    font.family: M3Theme.iconFont
                    font.pixelSize: 24
                    color: M3Theme.m3OnPrimaryContainer
                }
            }

            // Regular icon
            Text {
                visible: !leadingAvatar && leadingIcon !== ""
                anchors.centerIn: parent
                text: leadingIcon
                font.family: "Material Symbols Outlined"
                font.pixelSize: leadingSize
                color: iconColor
            }

            // Image
            Image {
                visible: leadingImageSource !== ""
                anchors.fill: parent
                source: leadingImageSource
                fillMode: Image.PreserveAspectCrop

                // Circular clip for avatar mode
                layer.enabled: leadingAvatar
                layer.effect:
                // Would need ShaderEffect for proper circle clip
                Item {}
            }
        }

        // Text content
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 2

            // Overline
            Text {
                visible: hasOverline
                Layout.fillWidth: true
                text: overline
                font.family: M3Theme.fontFamily
                font.pixelSize: 11
                font.weight: Font.Medium
                font.letterSpacing: 0.5
                color: subtitleColor
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }

            // Title
            Text {
                Layout.fillWidth: true
                text: title
                font.family: M3Theme.fontFamily
                font.pixelSize: 16
                font.weight: Font.Normal
                color: titleColor
                elide: Text.ElideRight
                maximumLineCount: 1
                textFormat: Text.PlainText
            }

            // Subtitle
            Text {
                visible: hasSubtitle
                Layout.fillWidth: true
                text: subtitle
                font.family: M3Theme.fontFamily
                font.pixelSize: 14
                font.weight: Font.Normal
                color: subtitleColor
                elide: Text.ElideRight
                maximumLineCount: lines === "three-line" ? 2 : 1
                wrapMode: lines === "three-line" ? Text.WordWrap : Text.NoWrap
                textFormat: Text.PlainText
            }
        }

        // Trailing content
        Item {
            visible: hasTrailing
            Layout.preferredWidth: trailingLoader.item ? trailingLoader.item.implicitWidth : (trailingIcon !== "" ? 24 : trailingTextLabel.implicitWidth)
            Layout.preferredHeight: trailingLoader.item ? trailingLoader.item.implicitHeight : 24
            Layout.alignment: Qt.AlignVCenter

            // Trailing icon
            Rectangle {
                visible: trailingIcon !== "" && trailingContent === null
                anchors.centerIn: parent
                width: 32
                height: 32
                radius: 16
                color: trailingIconMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: trailingIcon
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 24
                    color: iconColor
                }

                MouseArea {
                    id: trailingIconMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        listItem.trailingClicked();
                    }
                }
            }

            // Trailing text
            Text {
                id: trailingTextLabel
                visible: trailingText !== "" && trailingIcon === "" && trailingContent === null
                anchors.centerIn: parent
                text: trailingText
                font.family: M3Theme.fontFamily
                font.pixelSize: 14
                color: subtitleColor
            }

            // Custom trailing content
            Loader {
                id: trailingLoader
                anchors.centerIn: parent
                sourceComponent: trailingContent
            }
        }
    }

    // ========================================
    // Divider
    // ========================================

    Rectangle {
        visible: showDivider
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: hasLeading ? 72 : 16
        height: 1
        color: M3Theme.m3OutlineVariant
        opacity: 0.5
    }

    // ========================================
    // Interaction
    // ========================================

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: clickable && enabled
        cursorShape: clickable && enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        enabled: listItem.enabled && clickable

        onClicked: {
            if (enabled && clickable) {
                listItem.clicked();
            }
        }

        onPressed: {
            if (enabled && clickable) {
                listItem.pressed();
            }
        }

        onReleased: {
            if (enabled && clickable) {
                listItem.released();
            }
        }
    }
}
