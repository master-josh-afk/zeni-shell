import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../theme"
import "../../service" as Service

// ============================================================================
// PanelPopupBase - Bar-connected popup that flows from the bar
// ============================================================================
// A Material 3 styled popup that visually connects to the bar with squared
// top corners and inverted curve "ears" for a fluid, joined appearance.
// Slides down from the bar position.
//
// Usage:
//   PanelPopupBase {
//       id: myPopup
//       barWindow: bar
//       anchorItem: someWidget
//       popupWidth: 320
//       popupHeight: 400
//
//       content: ColumnLayout {
//           // Your content here
//       }
//   }
// ============================================================================

PanelWindow {
    id: popup

    // ========================================
    // Public Properties
    // ========================================

    property bool isOpen: false
    property bool isClosing: false

    // Parent references
    property var barWindow: null
    property var anchorItem: null

    // Popup dimensions
    property int popupWidth: 320
    property int popupHeight: 400

    // Content margins inside the popup
    property int contentMargins: 20

    // Visual customization
    property int curveSize: 14
    property color backgroundColor: M3Theme.m3SurfaceContainer

    // Content component
    property alias content: contentLoader.sourceComponent
    property alias contentItem: contentLoader.item

    // ========================================
    // Bar Configuration (from settings)
    // ========================================
    property string barPosition: Service.SettingsService.barPosition
    property int barHeight: Service.SettingsService.barHeight
    property bool barFloating: Service.SettingsService.barFloating
    property int barMargin: Service.SettingsService.barMargin
    property real barOpacity: Service.SettingsService.barOpacity
    property string barStyle: Service.SettingsService.barStyle
    property bool isIslands: barStyle === "islands"
    property bool isPill: barStyle === "pill"
    property bool isFull: barStyle === "full"

    // Calculate if we should show connected style:
    // - Must be full bar style (not islands or pill)
    // - Must not be floating
    // - Bar must have reasonable opacity (> 0.5) to actually be visible
    // Explicit check: NOT islands AND NOT pill AND NOT floating AND has visible opacity
    property bool showConnectedStyle: !isIslands && !isPill && !barFloating && barOpacity > 0.5
    
    // Extra gap for non-connected popups (islands/pill/floating)
    property int floatingGap: 8

    // ========================================
    // Signals
    // ========================================
    signal opened
    signal closed

    // ========================================
    // Window Configuration
    // ========================================

    visible: isOpen || isClosing
    screen: barWindow ? barWindow.screen : null

    anchors {
        top: barPosition === "top"
        bottom: barPosition === "bottom"
        left: true
        right: true
    }

    // Position below/above the bar - with extra gap when not connected
    margins {
        top: barPosition === "top" ? barHeight + (barFloating ? barMargin : 0) + (showConnectedStyle ? 0 : floatingGap) : 0
        bottom: barPosition === "bottom" ? barHeight + (barFloating ? barMargin : 0) + (showConnectedStyle ? 0 : floatingGap) : 0
        left: 0
        right: 0
    }

    implicitHeight: popupHeight + (showConnectedStyle ? curveSize : 0)

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay

    // ========================================
    // Public Methods
    // ========================================

    function open() {
        if (!isOpen && !isClosing) {
            isOpen = true;
            openAnimation.start();
            opened();
        }
    }

    function close() {
        if (isOpen && !isClosing) {
            isClosing = true;
            closeAnimation.start();
        }
    }

    function toggle() {
        if (isOpen || isClosing) close();
        else open();
    }

    // ========================================
    // Animations
    // ========================================

    ParallelAnimation {
        id: openAnimation

        NumberAnimation {
            target: panel
            property: "opacity"
            from: 0
            to: 1
            duration: M3Theme.animSlow
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: panelTranslate
            property: "y"
            from: barPosition === "top" ? -panel.height : panel.height
            to: 0
            duration: M3Theme.animVerySlow
            easing.type: Easing.OutCubic
        }
    }

    SequentialAnimation {
        id: closeAnimation

        ParallelAnimation {
            NumberAnimation {
                target: panel
                property: "opacity"
                from: 1
                to: 0
                duration: M3Theme.animMedium
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                target: panelTranslate
                property: "y"
                from: 0
                to: barPosition === "top" ? -panel.height : panel.height
                duration: M3Theme.animMedium
                easing.type: Easing.InCubic
            }
        }

        ScriptAction {
            script: {
                popup.isOpen = false;
                popup.isClosing = false;
                popup.closed();
            }
        }
    }

    // ========================================
    // Click Outside to Close
    // ========================================
    MouseArea {
        anchors.fill: parent
        onClicked: popup.close()
    }

    // ========================================
    // Panel Content
    // ========================================
    Rectangle {
        id: panel

        // Position based on anchor item
        x: {
            if (!anchorItem || !barWindow) return (parent.width - width) / 2;
            
            // Get anchor item's center position relative to screen
            var itemCenter = anchorItem.mapToItem(null, anchorItem.width / 2, 0).x;
            // Center popup on the anchor item
            var targetX = itemCenter - width / 2;
            
            // Clamp to screen bounds with padding
            var padding = 12;
            targetX = Math.max(padding, Math.min(targetX, parent.width - width - padding));
            
            return targetX;
        }

        anchors.top: barPosition === "top" ? parent.top : undefined
        anchors.bottom: barPosition === "bottom" ? parent.bottom : undefined

        width: popupWidth
        height: popupHeight

        // Only apply bar opacity when connected to bar, otherwise FULLY OPAQUE solid background
        // In non-connected mode (islands/pill/floating), always use solid opaque background
        color: {
            if (showConnectedStyle) {
                // Connected to bar - match bar's transparency
                return Qt.rgba(backgroundColor.r, backgroundColor.g, backgroundColor.b, barOpacity);
            } else {
                // Floating popup - always solid, never transparent
                return M3Theme.m3SurfaceContainer;
            }
        }
        radius: 24
        
        // Add subtle border when not connected (islands/pill/floating mode)
        border.width: showConnectedStyle ? 0 : 1
        border.color: showConnectedStyle ? "transparent" : M3Theme.m3OutlineVariant
        
        // Shadow for floating popups (non-connected mode)
        Rectangle {
            visible: !showConnectedStyle
            anchors.fill: parent
            anchors.topMargin: 4
            radius: parent.radius
            color: Qt.rgba(0, 0, 0, 0.25)
            z: -1
        }

        // Slide transform
        transform: Translate {
            id: panelTranslate
            y: barPosition === "top" ? -panel.height : panel.height
        }

        // Start hidden (animated to 1 when opened)
        // NOTE: This is the panel's visibility opacity, not background opacity
        opacity: 0
        
        // Layer to ensure no transparency inheritance issues
        layer.enabled: !showConnectedStyle
        layer.smooth: true

        // ========================================
        // Connected Style Elements (when bar is full)
        // ========================================

        // Square off top/bottom corners (connected to bar)
        Rectangle {
            visible: showConnectedStyle
            anchors.top: barPosition === "top" ? parent.top : undefined
            anchors.bottom: barPosition === "bottom" ? parent.bottom : undefined
            anchors.left: parent.left
            width: parent.radius
            height: parent.radius
            color: parent.color
        }
        Rectangle {
            visible: showConnectedStyle
            anchors.top: barPosition === "top" ? parent.top : undefined
            anchors.bottom: barPosition === "bottom" ? parent.bottom : undefined
            anchors.right: parent.right
            width: parent.radius
            height: parent.radius
            color: parent.color
        }

        // Left inverted curve
        Canvas {
            id: leftCurve
            visible: showConnectedStyle
            anchors.right: panel.left
            anchors.top: barPosition === "top" ? panel.top : undefined
            anchors.bottom: barPosition === "bottom" ? panel.bottom : undefined
            width: curveSize
            height: curveSize

            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.fillStyle = Qt.rgba(backgroundColor.r, backgroundColor.g, backgroundColor.b, barOpacity);
                ctx.beginPath();
                if (barPosition === "top") {
                    // Curve at top-left outside corner
                    ctx.moveTo(width, 0);
                    ctx.lineTo(width, height);
                    ctx.quadraticCurveTo(width, 0, 0, 0);
                } else {
                    // Curve at bottom-left outside corner
                    ctx.moveTo(width, height);
                    ctx.lineTo(width, 0);
                    ctx.quadraticCurveTo(width, height, 0, height);
                }
                ctx.closePath();
                ctx.fill();
            }

            Connections {
                target: M3Theme
                function onM3SurfaceContainerChanged() { leftCurve.requestPaint(); }
            }
            Connections {
                target: popup
                function onBarPositionChanged() { leftCurve.requestPaint(); }
                function onBarOpacityChanged() { leftCurve.requestPaint(); }
            }
        }

        // Right inverted curve
        Canvas {
            id: rightCurve
            visible: showConnectedStyle
            anchors.left: panel.right
            anchors.top: barPosition === "top" ? panel.top : undefined
            anchors.bottom: barPosition === "bottom" ? panel.bottom : undefined
            width: curveSize
            height: curveSize

            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.fillStyle = Qt.rgba(backgroundColor.r, backgroundColor.g, backgroundColor.b, barOpacity);
                ctx.beginPath();
                if (barPosition === "top") {
                    // Curve at top-right outside corner
                    ctx.moveTo(0, 0);
                    ctx.lineTo(0, height);
                    ctx.quadraticCurveTo(0, 0, width, 0);
                } else {
                    // Curve at bottom-right outside corner
                    ctx.moveTo(0, height);
                    ctx.lineTo(0, 0);
                    ctx.quadraticCurveTo(0, height, width, height);
                }
                ctx.closePath();
                ctx.fill();
            }

            Connections {
                target: M3Theme
                function onM3SurfaceContainerChanged() { rightCurve.requestPaint(); }
            }
            Connections {
                target: popup
                function onBarPositionChanged() { rightCurve.requestPaint(); }
                function onBarOpacityChanged() { rightCurve.requestPaint(); }
            }
        }

        // ========================================
        // Prevent clicks from closing
        // ========================================
        MouseArea {
            anchors.fill: parent
            onClicked: {} // Absorb clicks
        }

        // ========================================
        // Content Loader
        // ========================================
        Loader {
            id: contentLoader
            anchors.fill: parent
            anchors.margins: popup.contentMargins
        }
    }
}

