import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// ProgressBar - Material 3 styled progress bar component
// ============================================================================
// A progress indicator for showing determinate or indeterminate loading states.
//
// Usage:
//   ProgressBar {
//       value: 0.5  // 50% progress
//   }
//
//   // Indeterminate loading
//   ProgressBar {
//       indeterminate: true
//   }
// ============================================================================

Item {
    id: progressBar

    // ========================================
    // Public Properties
    // ========================================

    // Progress value (0.0 to 1.0)
    property real value: 0

    // Indeterminate mode (animated, no specific progress)
    property bool indeterminate: false

    // Visual customization
    property int trackHeight: 4
    property int radius: trackHeight / 2

    // Colors
    property color trackColor: M3Theme.m3SurfaceContainerHighest
    property color progressColor: M3Theme.m3Primary

    // Animation speed for indeterminate mode (ms)
    property int animationDuration: 1500

    // ========================================
    // Computed Properties
    // ========================================

    readonly property real clampedValue: Math.max(0, Math.min(1, value))

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: 200
    implicitHeight: trackHeight

    // ========================================
    // Track Background
    // ========================================

    Rectangle {
        id: track
        anchors.fill: parent
        radius: progressBar.radius
        color: trackColor
        clip: true

        // ========================================
        // Determinate Progress Indicator
        // ========================================

        Rectangle {
            id: determinateIndicator
            visible: !indeterminate
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: parent.width * clampedValue
            radius: progressBar.radius
            color: progressColor

            Behavior on width {
                NumberAnimation {
                    duration: M3Theme.animSlow
                    easing.type: Easing.OutCubic
                }
            }
        }

        // ========================================
        // Indeterminate Progress Indicator
        // ========================================

        Rectangle {
            id: indeterminateIndicator
            visible: indeterminate
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: parent.width * 0.3
            radius: progressBar.radius
            color: progressColor

            // Position controlled by animation
            x: 0

            SequentialAnimation on x {
                running: indeterminate
                loops: Animation.Infinite

                NumberAnimation {
                    from: -indeterminateIndicator.width
                    to: track.width
                    duration: animationDuration
                    easing.type: Easing.InOutQuad
                }
            }

            // Width animation for more dynamic feel
            SequentialAnimation on width {
                running: indeterminate
                loops: Animation.Infinite

                NumberAnimation {
                    from: track.width * 0.2
                    to: track.width * 0.4
                    duration: animationDuration / 2
                    easing.type: Easing.InOutQuad
                }

                NumberAnimation {
                    from: track.width * 0.4
                    to: track.width * 0.2
                    duration: animationDuration / 2
                    easing.type: Easing.InOutQuad
                }
            }
        }

        // Secondary indeterminate indicator (for smoother animation)
        Rectangle {
            id: indeterminateIndicator2
            visible: indeterminate
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: parent.width * 0.2
            radius: progressBar.radius
            color: progressColor
            opacity: 0.5

            x: 0

            SequentialAnimation on x {
                running: indeterminate
                loops: Animation.Infinite

                PauseAnimation {
                    duration: animationDuration * 0.3
                }

                NumberAnimation {
                    from: -indeterminateIndicator2.width
                    to: track.width
                    duration: animationDuration * 0.7
                    easing.type: Easing.InOutQuad
                }
            }
        }
    }

    // ========================================
    // Stop Indicator (rounded end caps)
    // ========================================

    // Start cap
    Rectangle {
        visible: !indeterminate && clampedValue > 0
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: trackHeight
        height: trackHeight
        radius: trackHeight / 2
        color: progressColor
    }

    // End cap (at progress position)
    Rectangle {
        visible: !indeterminate && clampedValue > 0 && clampedValue < 1
        x: Math.max(0, parent.width * clampedValue - trackHeight)
        anchors.verticalCenter: parent.verticalCenter
        width: trackHeight
        height: trackHeight
        radius: trackHeight / 2
        color: progressColor
    }
}
