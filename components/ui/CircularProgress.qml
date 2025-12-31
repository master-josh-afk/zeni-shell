import QtQuick
import "../theme"

// ============================================================================
// CircularProgress - Material 3 styled circular progress indicator
// ============================================================================
// A circular progress indicator for showing loading states.
//
// Usage:
//   CircularProgress {
//       size: 48
//       value: 0.75  // 75% progress
//   }
//
//   // Indeterminate spinner
//   CircularProgress {
//       indeterminate: true
//   }
// ============================================================================

Item {
    id: circularProgress

    // ========================================
    // Public Properties
    // ========================================

    // Progress value (0.0 to 1.0)
    property real value: 0

    // Indeterminate mode (spinning animation)
    property bool indeterminate: true

    // Size of the circular progress
    property int size: 40

    // Stroke width
    property int strokeWidth: 4

    // Colors
    property color trackColor: M3Theme.m3SurfaceContainerHighest
    property color progressColor: M3Theme.m3Primary

    // Show track background
    property bool showTrack: false

    // Animation speed (ms for full rotation in indeterminate mode)
    property int animationDuration: 1400

    // ========================================
    // Computed Properties
    // ========================================

    readonly property real clampedValue: Math.max(0, Math.min(1, value))
    readonly property real startAngle: -90  // Start from top
    readonly property real radius: (size - strokeWidth) / 2

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: size
    implicitHeight: size

    // ========================================
    // Rotation for indeterminate mode
    // ========================================

    rotation: indeterminate ? _rotation : 0
    property real _rotation: 0

    NumberAnimation on _rotation {
        running: indeterminate
        from: 0
        to: 360
        duration: animationDuration
        loops: Animation.Infinite
    }

    // ========================================
    // Canvas for drawing
    // ========================================

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true

        // Redraw when properties change
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            ctx.clearRect(0, 0, width, height);

            var centerX = width / 2;
            var centerY = height / 2;
            var r = circularProgress.radius;

            // Draw track (background circle)
            if (showTrack) {
                ctx.beginPath();
                ctx.arc(centerX, centerY, r, 0, 2 * Math.PI);
                ctx.lineWidth = strokeWidth;
                ctx.strokeStyle = trackColor;
                ctx.lineCap = "round";
                ctx.stroke();
            }

            // Draw progress arc
            ctx.beginPath();

            var startRad = (startAngle) * Math.PI / 180;
            var sweepAngle;

            if (indeterminate) {
                // Indeterminate: draw a partial arc that appears to chase itself
                sweepAngle = 0.75 * 2 * Math.PI;  // 270 degrees
                // Animate the sweep for more dynamic feel
                sweepAngle = (0.3 + 0.45 * Math.abs(Math.sin(_sweepPhase * Math.PI / 180))) * 2 * Math.PI;
            } else {
                // Determinate: draw arc based on value
                sweepAngle = clampedValue * 2 * Math.PI;
            }

            var endRad = startRad + sweepAngle;

            ctx.arc(centerX, centerY, r, startRad, endRad);
            ctx.lineWidth = strokeWidth;
            ctx.strokeStyle = progressColor;
            ctx.lineCap = "round";
            ctx.stroke();
        }

        // Property for sweep animation in indeterminate mode
        property real _sweepPhase: 0

        NumberAnimation on _sweepPhase {
            running: indeterminate
            from: 0
            to: 360
            duration: animationDuration * 1.5
            loops: Animation.Infinite
        }

        // Trigger repaint on property changes
        Connections {
            target: circularProgress
            function onValueChanged() {
                canvas.requestPaint();
            }
            function onIndeterminateChanged() {
                canvas.requestPaint();
            }
        }

        // Repaint on sweep phase change (for indeterminate mode)
        on_SweepPhaseChanged: {
            if (indeterminate) {
                requestPaint();
            }
        }
    }

    // ========================================
    // Accessibility
    // ========================================

    Accessible.role: Accessible.ProgressBar
    Accessible.name: indeterminate ? "Loading" : "Progress: " + Math.round(clampedValue * 100) + "%"
}
