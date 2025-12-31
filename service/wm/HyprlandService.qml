import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    property ListModel workspaces: ListModel {}
    property var windows: []
    property int focusedWindowIndex: -1

    signal workspaceChanged
    signal activeWindowChanged
    signal windowListChanged

    property var workspaceCache: []

    function initialize() {
        refresh();
        console.log("[HyprlandService] Service started");
    }

    Timer {
        interval: 250
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Process {
        id: getWorkspacesProcess
        running: false
        command: ["hyprctl", "workspaces", "-j"]
        property string outputBuffer: ""

        stdout: SplitParser {
            splitMarker: ""
            onRead: data => { getWorkspacesProcess.outputBuffer += data; }
        }

        onExited: function(exitCode) {
            const data = getWorkspacesProcess.outputBuffer.trim();
            getWorkspacesProcess.outputBuffer = "";

            if (exitCode === 0 && data) {
                try {
                    const result = JSON.parse(data);
                    if (result && Array.isArray(result)) {
                        const workspaceList = [];
                        for (let i = 0; i < result.length; i++) {
                            const ws = result[i];
                            if (ws.id < 0) continue;
                            workspaceList.push({
                                id: ws.id,
                                idx: ws.id,
                                name: ws.name || ("Workspace " + ws.id),
                                output: ws.monitor || "",
                                isActive: false,
                                isFocused: false,
                                isOccupied: (ws.windows || 0) > 0
                            });
                        }
                        workspaceList.sort((a, b) => a.id - b.id);
                        root.workspaceCache = workspaceList;
                        getActiveWorkspaceProcess.running = true;
                    }
                } catch (e) {
                    console.log("[HyprlandService] Parse workspaces error:", e);
                }
            }
        }
    }

    Process {
        id: getActiveWorkspaceProcess
        running: false
        command: ["hyprctl", "activeworkspace", "-j"]
        property string outputBuffer: ""

        stdout: SplitParser {
            splitMarker: ""
            onRead: data => { getActiveWorkspaceProcess.outputBuffer += data; }
        }

        onExited: function(exitCode) {
            const data = getActiveWorkspaceProcess.outputBuffer.trim();
            getActiveWorkspaceProcess.outputBuffer = "";

            if (exitCode === 0 && data) {
                try {
                    const result = JSON.parse(data);
                    if (result && result.id !== undefined) {
                        const activeId = result.id;

                        for (let i = 0; i < root.workspaceCache.length; i++) {
                            const isActive = root.workspaceCache[i].id === activeId;
                            root.workspaceCache[i].isActive = isActive;
                            root.workspaceCache[i].isFocused = isActive;
                        }

                        root.workspaces.clear();
                        for (let i = 0; i < root.workspaceCache.length; i++) {
                            root.workspaces.append(root.workspaceCache[i]);
                        }
                        root.workspaceChanged();
                    }
                } catch (e) {
                    console.log("[HyprlandService] Parse active workspace error:", e);
                }
            }
        }
    }

    Process {
        id: getActiveWindowProcess
        running: false
        command: ["hyprctl", "activewindow", "-j"]
        property string outputBuffer: ""

        stdout: SplitParser {
            splitMarker: ""
            onRead: data => { getActiveWindowProcess.outputBuffer += data; }
        }

        onExited: function(exitCode) {
            const data = getActiveWindowProcess.outputBuffer.trim();
            getActiveWindowProcess.outputBuffer = "";

            if (exitCode === 0 && data && data !== "{}") {
                try {
                    const result = JSON.parse(data);
                    if (result && (result.class || result.initialClass)) {
                        // Update windows list with focused state
                        root.activeWindowChanged();
                    }
                } catch (e) {
                    console.log("[HyprlandService] Parse active window error:", e);
                }
            }
        }
    }

    Process {
        id: switchWorkspaceProcess
        running: false
        onExited: function(exitCode) {
            if (exitCode === 0) Qt.callLater(root.refresh);
        }
    }

    function refresh() {
        getWorkspacesProcess.running = true;
        getActiveWindowProcess.running = true;
    }

    function switchToWorkspace(workspace) {
        switchWorkspaceProcess.command = ["hyprctl", "dispatch", "workspace", workspace.idx.toString()];
        switchWorkspaceProcess.running = true;
    }

    function focusWindow(window) {
        Quickshell.execDetached(["hyprctl", "dispatch", "focuswindow", "address:" + window.id]);
    }

    function closeWindow(window) {
        Quickshell.execDetached(["hyprctl", "dispatch", "closewindow", "address:" + window.id]);
    }

    function logout() {
        Quickshell.execDetached(["hyprctl", "dispatch", "exit"]);
    }
}
