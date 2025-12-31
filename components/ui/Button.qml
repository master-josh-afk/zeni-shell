import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// Button - Material 3 styled button with multiple variants
// ============================================================================
// A versatile button component following Material Design 3 guidelines.
//
// Usage:
//   Button {
//       text: "Click Me"
//       variant: "filled"  // "filled", "outlined", "text", "tonal", "elevated"
//       icon: "add"        // Material Symbols icon name (optional)
//       onClicked: doSomething()
//   }
// ============================================================================

Rectangle {
    id: button

    // ========================================
    // Public Properties
    // ========================================

    // Button text
    property string text: ""

    // Material Symbol icon (optional, shows before text)
    property string icon: ""

    // Button variant: "filled", "outlined", "text", "tonal", "elevated"
    property string variant: "filled"

    // Size: "small", "medium", "large"
    property string size: "medium"

    // Enable/disable state
    property bool enabled: true

    // Loading state (shows spinner instead of content)
    property bool loading: false

    // Custom colors (override defaults)
    property color customBackgroundColor: "transparent"
    property color customTextColor: "transparent"
    property bool useCustomColors: false

    // ========================================
    // Signals
    // ========================================

    signal clicked
    signal pressed
    signal released

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool isFilled: variant === "filled"
    readonly property bool isOutlined: variant === "outlined"
    readonly property bool isText: variant === "text"
    readonly property bool isTonal: variant === "tonal"
    readonly property bool isElevated: variant === "elevated"

    readonly property int buttonHeight: {
        switch (size) {
        case "small":
            return 32;
        case "large":
            return 48;
        default:
            return 40;
        }
    }

    readonly property int fontSize: {
        switch (size) {
        case "small":
            return 12;
        case "large":
            return 16;
        default:
            return 14;
        }
    }

    readonly property int iconSize: {
        switch (size) {
        case "small":
            return 16;
        case "large":
            return 22;
        default:
            return 18;
        }
    }

    readonly property int horizontalPadding: {
        if (icon !== "" && text === "")
            return buttonHeight / 2 - iconSize / 2;  // Icon-only button
        switch (size) {
        case "small":
            return 12;
        case "large":
            return 28;
        default:
            return 24;
        }
    }

    // Background color based on variant
    readonly property color backgroundColor: {
        if (useCustomColors && customBackgroundColor !== Qt.rgba(0, 0, 0, 0))
            return customBackgroundColor;
        if (!enabled)
            return M3Theme.m3SurfaceContainerHighest;

        switch (variant) {
        case "filled":
            return mouseArea.pressed ? Qt.darker(M3Theme.m3Primary, 1.1) : (mouseArea.containsMouse ? Qt.lighter(M3Theme.m3Primary, 1.1) : M3Theme.m3Primary);
        case "tonal":
            return mouseArea.pressed ? Qt.darker(M3Theme.m3SecondaryContainer, 1.1) : (mouseArea.containsMouse ? Qt.lighter(M3Theme.m3SecondaryContainer, 1.1) : M3Theme.m3SecondaryContainer);
        case "elevated":
            return mouseArea.pressed ? M3Theme.m3SurfaceContainerHigh : (mouseArea.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh);
        case "outlined":
        case "text":
            return mouseArea.pressed ? M3Theme.m3SurfaceContainerHighest : (mouseArea.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent");
        default:
            return M3Theme.m3Primary;
        }
    }

    // Text color based on variant
    readonly property color textColor: {
        if (useCustomColors && customTextColor !== Qt.rgba(0, 0, 0, 0))
            return customTextColor;
        if (!enabled)
            return M3Theme.m3OnSurfaceVariant;

        switch (variant) {
        case "filled":
            return M3Theme.m3OnPrimary;
        case "tonal":
            return M3Theme.m3OnSecondaryContainer;
        case "elevated":
        case "outlined":
        case "text":
            return M3Theme.m3Primary;
        default:
            return M3Theme.m3OnPrimary;
        }
    }

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: contentRow.implicitWidth + horizontalPadding * 2
    implicitHeight: buttonHeight
    radius: buttonHeight / 2

    color: backgroundColor

    border.color: isOutlined ? (enabled ? M3Theme.m3Outline : M3Theme.m3OutlineVariant) : "transparent"
    border.width: isOutlined ? 1 : 0

    opacity: enabled ? 1 : 0.6

    // Elevation shadow for elevated variant
    Rectangle {
        visible: isElevated && enabled
        anchors.fill: parent
        anchors.topMargin: 2
        radius: parent.radius
        color: Qt.rgba(0, 0, 0, 0.15)
        z: -1
    }

    Behavior on color {
        ColorAnimation {
            duration: M3Theme.animNormal
        }
    }

    Behavior on scale {
        NumberAnimation {
            duration: M3Theme.animFast
            easing.type: Easing.OutCubic
        }
    }

    // Press scale effect
    scale: mouseArea.pressed && enabled ? 0.97 : 1.0

    // ========================================
    // Content
    // ========================================

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: text !== "" && icon !== "" ? 8 : 0
        visible: !loading

        // Icon
        Text {
            visible: icon !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: icon
            font.family: M3Theme.iconFont
            font.pixelSize: iconSize
            color: textColor

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animNormal
                }
            }
        }

        // Label
        Text {
            visible: text !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: button.text
            font.family: M3Theme.fontFamily
            font.pixelSize: fontSize
            font.weight: Font.Medium
            color: textColor

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animNormal
                }
            }
        }
    }

    // Loading spinner
    Item {
        visible: loading
        anchors.centerIn: parent
        width: iconSize
        height: iconSize

        Rectangle {
            id: spinner
            anchors.centerIn: parent
            width: parent.width
            height: parent.height
            radius: width / 2
            color: "transparent"
            border.width: 2
            border.color: textColor

            // Create arc effect
            Rectangle {
                anchors.centerIn: parent
                width: parent.width
                height: parent.height
                radius: width / 2
                color: backgroundColor
                transformOrigin: Item.Center

                Rectangle {
                    width: parent.width / 2
                    height: parent.height
                    color: parent.color
                    anchors.left: parent.left
                }
            }

            RotationAnimation on rotation {
                running: loading
                loops: Animation.Infinite
                from: 0
                to: 360
                duration: 1000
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
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        onClicked: {
            if (enabled && !loading) {
                button.clicked();
            }
        }

        onPressed: {
            if (enabled && !loading) {
                button.pressed();
            }
        }

        onReleased: {
            if (enabled && !loading) {
                button.released();
            }
        }
    }
}
