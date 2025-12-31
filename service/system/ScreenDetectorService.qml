pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Wayland

// ScreenDetectorService - Detects which screen the cursor is currently on
// Creates a temporary invisible PanelWindow to detect the active screen
Singleton {
    id: root

    // Current detected screen (updated when detection runs)
    property var currentScreen: Quickshell.screens[0]

    // Pending callback to execute once screen is detected
    property var pendingCallback: null

    // Signal emitted when screen detection completes
    signal screenDetected(var screen)

    onScreenDetected: function(screen) {
        currentScreen = screen;
        detectionDebounce.restart();
    }

    // Execute callback with the screen where the cursor currently is
    // On single-monitor: executes immediately
    // On multi-monitor: briefly opens invisible window to detect
    function withCurrentScreen(callback) {
        if (pendingCallback) {
            console.log("[ScreenDetector] Detection already pending, ignoring");
            return;
        }

        // Single monitor - execute immediately
        if (Quickshell.screens.length === 1) {
            callback(Quickshell.screens[0]);
            return;
        }

        // Multi-monitor - need async detection
        pendingCallback = callback;
        detectorLoader.active = true;
    }

    // Get current screen synchronously (may be stale on multi-monitor)
    function getCurrentScreen() {
        return currentScreen || Quickshell.screens[0];
    }

    // Debounce timer to ensure stable detection
    Timer {
        id: detectionDebounce
        running: false
        interval: 20
        onTriggered: {
            if (pendingCallback && currentScreen) {
                console.log("[ScreenDetector] Detected screen:", currentScreen.name);
                pendingCallback(currentScreen);
                pendingCallback = null;
            }
            detectorLoader.active = false;
        }
    }

    // Invisible PanelWindow to detect cursor screen
    Loader {
        id: detectorLoader
        active: false

        sourceComponent: PanelWindow {
            implicitWidth: 0
            implicitHeight: 0
            color: "transparent"
            WlrLayershell.exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "zenith-screen-detector"
            mask: Region {}

            onScreenChanged: root.screenDetected(screen)
        }
    }
}
