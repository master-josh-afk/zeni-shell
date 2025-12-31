import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// Chip - Material 3 styled chip component
// ============================================================================
// Compact elements for inputs, attributes, filters, or actions.
//
// Usage:
//   Chip {
//       text: "Filter"
//       variant: "filter"
//       selected: true
//   }
//
//   Chip {
//       text: "Tag"
//       icon: "label"
//       variant: "input"
//       removable: true
//       onRemoved: removeTag()
//   }
// ============================================================================

Rectangle {
    id: chip

    // ========================================
    // Public Properties
    // ========================================

    // Chip text (required)
    property string text: ""

    // Leading icon (Material Symbol)
    property string icon: ""

    // Avatar image source (alternative to icon)
    property string avatarSource: ""

    // Chip variant: "assist", "filter", "input", "suggestion"
    property string variant: "assist"

    // State
    property bool enabled: true
    property bool selected: false
    property bool elevated: false

    // Removable chip (shows close button)
    property bool removable: false

    // ========================================
    // Signals
    // ========================================

    signal clicked
    signal removed

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool isAssist: variant === "assist"
    readonly property bool isFilter: variant === "filter"
    readonly property bool isInput: variant === "input"
    readonly property bool isSuggestion: variant === "suggestion"

    readonly property bool hasLeading: icon !== "" || avatarSource !== "" || (isFilter && selected)
    readonly property bool hasTrailing: removable

    readonly property int chipHeight: 32
    readonly property int iconSize: 18

    // Background color based on variant and state
    readonly property color backgroundColor: {
        if (!enabled)
            return M3Theme.m3SurfaceContainerHighest;

        if (selected) {
            return mouseArea.pressed ? Qt.darker(M3Theme.m3SecondaryContainer, 1.1) : (mouseArea.containsMouse ? Qt.lighter(M3Theme.m3SecondaryContainer, 1.05) : M3Theme.m3SecondaryContainer);
        }

        if (elevated) {
            return mouseArea.pressed ? M3Theme.m3SurfaceContainerHigh : (mouseArea.containsMouse ? M3Theme.m3SurfaceContainerHigh : M3Theme.m3SurfaceContainerLow || M3Theme.m3SurfaceContainer);
        }

        return mouseArea.pressed ? M3Theme.m3SurfaceContainerHighest : (mouseArea.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent");
    }

    readonly property color textColor: {
        if (!enabled)
            return M3Theme.m3OnSurfaceVariant;
        if (selected)
            return M3Theme.m3OnSecondaryContainer;
        return M3Theme.m3OnSurfaceVariant;
    }

    readonly property color borderColor: {
        if (!enabled)
            return M3Theme.m3OutlineVariant;
        if (selected || elevated)
            return "transparent";
        return M3Theme.m3Outline;
    }

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: contentRow.implicitWidth + (hasLeading ? 8 : 16) + (hasTrailing ? 8 : 16)
    implicitHeight: chipHeight

    radius: chipHeight / 2

    color: backgroundColor
    border.color: borderColor
    border.width: (selected || elevated) ? 0 : 1

    opacity: enabled ? 1 : 0.6

    Behavior on color {
        ColorAnimation {
            duration: M3Theme.animNormal
        }
    }

    Behavior on border.color {
        ColorAnimation {
            duration: M3Theme.animNormal
        }
    }

    // Scale on press
    scale: mouseArea.pressed && enabled ? 0.96 : 1.0

    Behavior on scale {
        NumberAnimation {
            duration: M3Theme.animFast
            easing.type: Easing.OutCubic
        }
    }

    // Elevation shadow
    Rectangle {
        visible: elevated && enabled
        anchors.fill: parent
        anchors.topMargin: 2
        radius: parent.radius
        color: Qt.rgba(0, 0, 0, 0.12)
        z: -1
    }

    // ========================================
    // Content
    // ========================================

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: 8

        // Leading content
        Item {
            visible: hasLeading
            width: iconSize
            height: iconSize
            anchors.verticalCenter: parent.verticalCenter

            // Check icon for selected filter chips
            Text {
                visible: isFilter && selected && icon === ""
                anchors.centerIn: parent
                text: "check"
                font.family: "Material Symbols Outlined"
                font.pixelSize: iconSize
                color: textColor
            }

            // Custom icon
            Text {
                visible: icon !== "" && avatarSource === ""
                anchors.centerIn: parent
                text: icon
                font.family: "Material Symbols Outlined"
                font.pixelSize: iconSize
                color: textColor
            }

            // Avatar image
            Rectangle {
                visible: avatarSource !== ""
                anchors.fill: parent
                radius: width / 2
                color: M3Theme.m3SurfaceContainerHighest
                clip: true

                Image {
                    anchors.fill: parent
                    source: avatarSource
                    fillMode: Image.PreserveAspectCrop
                }
            }
        }

        // Label
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: chip.text
            font.family: M3Theme.fontFamily
            font.pixelSize: 14
            font.weight: Font.Medium
            color: textColor

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animNormal
                }
            }
        }

        // Trailing remove button
        Rectangle {
            visible: hasTrailing
            width: iconSize
            height: iconSize
            radius: iconSize / 2
            anchors.verticalCenter: parent.verticalCenter
            color: removeMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

            Text {
                anchors.centerIn: parent
                text: "close"
                font.family: "Material Symbols Outlined"
                font.pixelSize: iconSize
                color: textColor
            }

            MouseArea {
                id: removeMA
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onClicked: {
                    if (enabled) {
                        chip.removed();
                    }
                }
            }
        }
    }

    // ========================================
    // Interaction
    // ========================================

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: enabled
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        onClicked: {
            if (enabled) {
                if (isFilter) {
                    chip.selected = !chip.selected;
                }
                chip.clicked();
            }
        }
    }
}
