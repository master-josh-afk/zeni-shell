import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// Slider - Material 3 styled slider component
// ============================================================================
// A customizable slider following Material Design 3 guidelines with:
// - Stop indicators at track ends
// - Track gap around handle
// - State layer animations
// - Value tooltip on drag
//
// Usage:
//   Slider {
//       width: 200
//       from: 0
//       to: 100
//       value: 50
//       onMoved: console.log("Value:", newValue)
//   }
// ============================================================================

Item {
    id: slider

    // ========================================
    // Public Properties
    // ========================================

    // Value range
    property real from: 0
    property real to: 100
    property real value: 0
    property real stepSize: 0  // 0 = continuous

    // Visual properties
    property int trackHeight: 6
    property int handleSize: 22
    property int stopIndicatorSize: 4
    property int trackGap: 6  // Gap between track and handle

    // Colors - Active (filled) side
    property color activeTrackColor: M3Theme.m3Primary
    property color activeStopColor: M3Theme.m3OnPrimary

    // Colors - Inactive (unfilled) side
    property color trackColor: M3Theme.m3SurfaceContainerHighest
    property color inactiveStopColor: M3Theme.m3OnSurfaceVariant

    // Colors - Handle
    property color handleColor: M3Theme.m3Primary
    property color handleStateLayerColor: M3Theme.m3Primary

    // Colors - Disabled state
    property color disabledTrackColor: M3Theme.m3SurfaceContainerHighest
    property color disabledActiveColor: M3Theme.m3OnSurface
    property color disabledHandleColor: M3Theme.m3OnSurface

    // State
    property bool enabled: true
    property bool showValue: false
    property bool showStopIndicators: true
    property bool live: true  // Emit moved signal during drag

    // Read-only computed properties
    readonly property real visualPosition: (value - from) / (to - from)
    readonly property bool pressed: handleMouseArea.pressed
    readonly property bool hovered: handleMouseArea.containsMouse

    // ========================================
    // Signals
    // ========================================

    signal moved(real newValue)
    signal handlePressed(bool isPressed)

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: 200
    implicitHeight: Math.max(handleSize + 16, trackHeight) + (showValue ? 32 : 0)

    opacity: enabled ? 1 : 0.38

    // ========================================
    // Internal Functions
    // ========================================

    function clampValue(val) {
        var clamped = Math.max(from, Math.min(to, val));
        if (stepSize > 0) {
            clamped = Math.round((clamped - from) / stepSize) * stepSize + from;
        }
        return clamped;
    }

    function setValueFromPosition(mouseX) {
        var trackStart = handleSize / 2;
        var trackEnd = slider.width - handleSize / 2;
        var trackWidth = trackEnd - trackStart;
        var pos = Math.max(0, Math.min(1, (mouseX - trackStart) / trackWidth));
        var newValue = from + pos * (to - from);
        value = clampValue(newValue);
    }

    // ========================================
    // Track Container
    // ========================================

    Item {
        id: trackContainer
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: slider.showValue ? 8 : 0
        height: slider.handleSize + 16

        // ========================================
        // Inactive Track (right side)
        // ========================================
        Rectangle {
            id: inactiveTrack
            anchors.right: parent.right
            anchors.rightMargin: slider.handleSize / 2 - slider.stopIndicatorSize / 2
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, parent.width * (1 - slider.visualPosition) - slider.handleSize / 2 - slider.trackGap - slider.stopIndicatorSize / 2)
            height: slider.trackHeight
            radius: slider.trackHeight / 2
            color: enabled ? slider.trackColor : slider.disabledTrackColor

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animMedium
                    easing.type: Easing.OutCubic
                }
            }

            // Inactive stop indicator (right end)
            Rectangle {
                visible: slider.showStopIndicators && slider.visualPosition < 0.98
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: slider.stopIndicatorSize
                height: slider.stopIndicatorSize
                radius: slider.stopIndicatorSize / 2
                color: enabled ? slider.inactiveStopColor : slider.disabledActiveColor
                opacity: 0.7

                Behavior on opacity {
                    NumberAnimation {
                        duration: M3Theme.animNormal
                    }
                }
            }
        }

        // ========================================
        // Active Track (left side)
        // ========================================
        Rectangle {
            id: activeTrack
            anchors.left: parent.left
            anchors.leftMargin: slider.handleSize / 2 - slider.stopIndicatorSize / 2
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, parent.width * slider.visualPosition - slider.handleSize / 2 - slider.trackGap - slider.stopIndicatorSize / 2)
            height: slider.trackHeight
            radius: slider.trackHeight / 2
            color: enabled ? slider.activeTrackColor : slider.disabledActiveColor

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animMedium
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on width {
                enabled: !handleMouseArea.pressed
                NumberAnimation {
                    duration: M3Theme.animFast
                    easing.type: Easing.OutCubic
                }
            }

            // Active stop indicator (left end)
            Rectangle {
                visible: slider.showStopIndicators && slider.visualPosition > 0.02
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: slider.stopIndicatorSize
                height: slider.stopIndicatorSize
                radius: slider.stopIndicatorSize / 2
                color: enabled ? slider.activeStopColor : M3Theme.m3Surface
                opacity: 0.9

                Behavior on opacity {
                    NumberAnimation {
                        duration: M3Theme.animNormal
                    }
                }
            }
        }

        // ========================================
        // Handle
        // ========================================
        Item {
            id: handleContainer
            x: (parent.width - slider.handleSize) * slider.visualPosition
            anchors.verticalCenter: parent.verticalCenter
            width: slider.handleSize
            height: slider.handleSize

            // State layer (hover/press ripple)
            Rectangle {
                id: stateLayer
                anchors.centerIn: parent
                width: slider.handleSize + 20
                height: slider.handleSize + 20
                radius: width / 2
                color: slider.handleStateLayerColor
                opacity: {
                    if (!enabled)
                        return 0;
                    if (handleMouseArea.pressed)
                        return 0.16;
                    if (handleMouseArea.containsMouse)
                        return 0.08;
                    return 0;
                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: M3Theme.animNormal
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on width {
                    NumberAnimation {
                        duration: M3Theme.animNormal
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on height {
                    NumberAnimation {
                        duration: M3Theme.animNormal
                        easing.type: Easing.OutCubic
                    }
                }
            }

            // Handle shadow
            Rectangle {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 2
                width: handle.width
                height: handle.height
                radius: handle.radius
                color: Qt.rgba(0, 0, 0, 0.2)
                visible: enabled

                Behavior on width {
                    NumberAnimation {
                        duration: M3Theme.animFast
                        easing.type: Easing.OutCubic
                    }
                }
            }

            // Handle
            Rectangle {
                id: handle
                anchors.centerIn: parent
                width: handleMouseArea.pressed ? slider.handleSize + 2 : slider.handleSize
                height: handleMouseArea.pressed ? slider.handleSize + 2 : slider.handleSize
                radius: height / 2
                color: enabled ? slider.handleColor : slider.disabledHandleColor

                Behavior on color {
                    ColorAnimation {
                        duration: M3Theme.animMedium
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on width {
                    NumberAnimation {
                        duration: M3Theme.animFast
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on height {
                    NumberAnimation {
                        duration: M3Theme.animFast
                        easing.type: Easing.OutCubic
                    }
                }
            }

            // Handle interaction area
            MouseArea {
                id: handleMouseArea
                anchors.fill: parent
                anchors.margins: -12  // Larger hit area
                hoverEnabled: slider.enabled
                cursorShape: slider.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                preventStealing: true

                property real startX: 0
                property real startValue: 0

                onPressed: function (mouse) {
                    if (!slider.enabled)
                        return;
                    startX = mouse.x;
                    startValue = slider.value;
                    slider.handlePressed(true);
                }

                onReleased: {
                    if (!slider.enabled)
                        return;
                    slider.handlePressed(false);
                    slider.moved(slider.value);
                }

                onPositionChanged: function (mouse) {
                    if (!slider.enabled || !pressed)
                        return;
                    var delta = mouse.x - startX;
                    var trackWidth = slider.width - slider.handleSize;
                    var valueDelta = delta / trackWidth * (slider.to - slider.from);
                    slider.value = slider.clampValue(startValue + valueDelta);
                    if (slider.live) {
                        slider.moved(slider.value);
                    }
                }
            }
        }

        // ========================================
        // Track Click Area
        // ========================================
        MouseArea {
            anchors.fill: parent
            anchors.topMargin: (parent.height - slider.trackHeight) / 2 - 8
            anchors.bottomMargin: (parent.height - slider.trackHeight) / 2 - 8
            enabled: slider.enabled
            preventStealing: false

            onPressed: function (mouse) {
                slider.setValueFromPosition(mouse.x);
                slider.moved(slider.value);
            }

            onPositionChanged: function (mouse) {
                if (pressed) {
                    slider.setValueFromPosition(mouse.x);
                    if (slider.live) {
                        slider.moved(slider.value);
                    }
                }
            }
        }
    }

    // ========================================
    // Value Tooltip
    // ========================================
    Rectangle {
        id: valueTooltip
        visible: slider.showValue
        anchors.bottom: trackContainer.top
        anchors.bottomMargin: 4
        x: Math.max(0, Math.min(slider.width - width, (slider.width - slider.handleSize) * slider.visualPosition + slider.handleSize / 2 - width / 2))
        width: valueText.implicitWidth + 20
        height: 32
        radius: 16
        color: M3Theme.m3Primary
        opacity: handleMouseArea.pressed ? 1 : 0
        scale: handleMouseArea.pressed ? 1 : 0.8
        transformOrigin: Item.Bottom

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animNormal
                easing.type: Easing.OutCubic
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: M3Theme.animNormal
                easing.type: Easing.OutCubic
            }
        }

        Text {
            id: valueText
            anchors.centerIn: parent
            text: Math.round(slider.value)
            font.family: M3Theme.fontFamily
            font.pixelSize: 14
            font.weight: Font.Medium
            color: M3Theme.m3OnPrimary
        }

        // Tooltip pointer
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.bottom
            anchors.topMargin: -6
            width: 12
            height: 12
            rotation: 45
            color: parent.color
        }
    }
}
