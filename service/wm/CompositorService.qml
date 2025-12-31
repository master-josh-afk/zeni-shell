pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    // Compositor detection
    property bool isHyprland: false
    property bool isNiri: false
    property bool isSway: false

    // Generic workspace and window data
    property ListModel workspaces: ListModel {}
    property int focusedWindowIndex: -1

    // Active window properties
    property string activeWindowTitle: ""
    property string activeWindowAppId: ""
    property bool hasActiveWindow: activeWindowAppId !== ""

    // Signals
    signal workspaceChanged
    signal activeWindowChanged
    signal windowListChanged

    // Backend reference
    property var backend: null

    Component.onCompleted: {
        detectCompositor();
    }

    function detectCompositor() {
        const hyprlandSignature = Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE");
        const niriSocket = Quickshell.env("NIRI_SOCKET");
        const swaySock = Quickshell.env("SWAYSOCK");

        if (niriSocket && niriSocket.length > 0) {
            isHyprland = false;
            isNiri = true;
            isSway = false;
            backendLoader.source = "NiriService.qml";
            console.log("[CompositorService] Detected Niri");
        } else if (hyprlandSignature && hyprlandSignature.length > 0) {
            isHyprland = true;
            isNiri = false;
            isSway = false;
            backendLoader.source = "HyprlandService.qml";
            console.log("[CompositorService] Detected Hyprland");
        } else if (swaySock && swaySock.length > 0) {
            isHyprland = false;
            isNiri = false;
            isSway = true;
            console.log("[CompositorService] Detected Sway (not implemented)");
        } else {
            // Fallback to Niri
            isHyprland = false;
            isNiri = true;
            isSway = false;
            backendLoader.source = "NiriService.qml";
            console.log("[CompositorService] Defaulting to Niri");
        }
    }

    Loader {
        id: backendLoader
        onLoaded: {
            if (item) {
                root.backend = item;
                setupBackendConnections();
                backend.initialize();
            }
        }
    }

    function setupBackendConnections() {
        if (!backend) return;

        backend.workspaceChanged.connect(() => {
            syncWorkspaces();
            workspaceChanged();
        });

        backend.activeWindowChanged.connect(() => {
            focusedWindowIndex = backend.focusedWindowIndex;
            syncActiveWindow();
            activeWindowChanged();
        });

        backend.windowListChanged.connect(() => {
            windowListChanged();
        });

        // Initial sync
        syncWorkspaces();
        syncActiveWindow();
        focusedWindowIndex = backend.focusedWindowIndex;
    }

    function syncActiveWindow() {
        if (!backend) return;
        const windows = backend.windows;
        const idx = backend.focusedWindowIndex;
        if (idx >= 0 && idx < windows.length) {
            activeWindowTitle = windows[idx].title || "";
            activeWindowAppId = windows[idx].appId || "";
        } else {
            activeWindowTitle = "";
            activeWindowAppId = "";
        }
    }

    function syncWorkspaces() {
        workspaces.clear();
        const ws = backend.workspaces;
        for (var i = 0; i < ws.count; i++) {
            workspaces.append(ws.get(i));
        }
    }

    // Computed properties for workspace indicator
    property int workspaceCount: workspaces.count

    function isWorkspaceActive(index) {
        if (index >= 0 && index < workspaces.count) {
            const ws = workspaces.get(index);
            return ws ? (ws.isFocused || ws.isActive) : false;
        }
        return false;
    }

    function hasWindows(index) {
        if (index >= 0 && index < workspaces.count) {
            const ws = workspaces.get(index);
            return ws ? ws.isOccupied : false;
        }
        return false;
    }

    // Public API
    function switchToWorkspace(workspace) {
        if (backend && backend.switchToWorkspace) {
            backend.switchToWorkspace(workspace);
        }
    }

    function switchToWorkspaceByIndex(index) {
        if (index >= 0 && index < workspaces.count) {
            const ws = workspaces.get(index);
            if (ws && backend && backend.switchToWorkspace) {
                backend.switchToWorkspace(ws);
            }
        }
    }

    function getCurrentWorkspace() {
        for (var i = 0; i < workspaces.count; i++) {
            const ws = workspaces.get(i);
            if (ws.isFocused) return ws;
        }
        return null;
    }

    function focusWindow(window) {
        if (backend && backend.focusWindow) {
            backend.focusWindow(window);
        }
    }

    function closeWindow(window) {
        if (backend && backend.closeWindow) {
            backend.closeWindow(window);
        }
    }

    function logout() {
        if (backend && backend.logout) {
            backend.logout();
        }
    }

    function formatAppName(appId) {
        if (!appId) return "";
        // Extract last segment from reverse domain notation (e.g., "org.kde.dolphin" -> "Dolphin")
        const name = appId.split(".").pop() || appId;
        return name.charAt(0).toUpperCase() + name.slice(1);
    }
}
