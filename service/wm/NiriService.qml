import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    property ListModel workspaces: ListModel {}
    property var windows: []
    property int focusedWindowIndex: -1
    property bool overviewActive: false

    signal workspaceChanged
    signal activeWindowChanged
    signal windowListChanged

    property var workspaceCache: ({})

    function initialize() {
        niriEventStream.connected = true;
        niriCommandSocket.connected = true;
        startEventStream();
        updateWorkspaces();
        updateWindows();
        console.log("[NiriService] Service started");
    }

    function sendSocketCommand(sock, command) {
        sock.write(JSON.stringify(command) + "\n");
        sock.flush();
    }

    function startEventStream() {
        sendSocketCommand(niriEventStream, "EventStream");
    }

    function updateWorkspaces() {
        sendSocketCommand(niriCommandSocket, "Workspaces");
    }

    function updateWindows() {
        sendSocketCommand(niriCommandSocket, "Windows");
    }

    Socket {
        id: niriCommandSocket
        path: Quickshell.env("NIRI_SOCKET")
        connected: false

        parser: SplitParser {
            onRead: function(line) {
                try {
                    const data = JSON.parse(line);
                    if (data && data.Ok) {
                        const res = data.Ok;
                        if (res.Windows) {
                            recollectWindows(res.Windows);
                        } else if (res.Workspaces) {
                            recollectWorkspaces(res.Workspaces);
                        }
                    }
                } catch (e) {
                    console.log("[NiriService] Parse error:", e);
                }
            }
        }
    }

    Socket {
        id: niriEventStream
        path: Quickshell.env("NIRI_SOCKET")
        connected: false

        parser: SplitParser {
            onRead: data => {
                try {
                    const event = JSON.parse(data.trim());

                    if (event.WorkspacesChanged) {
                        recollectWorkspaces(event.WorkspacesChanged.workspaces);
                    } else if (event.WindowOpenedOrChanged) {
                        handleWindowOpenedOrChanged(event.WindowOpenedOrChanged);
                    } else if (event.WindowClosed) {
                        handleWindowClosed(event.WindowClosed);
                    } else if (event.WindowsChanged) {
                        recollectWindows(event.WindowsChanged.windows);
                    } else if (event.WorkspaceActivated) {
                        updateWorkspaces();
                    } else if (event.WindowFocusChanged) {
                        handleWindowFocusChanged(event.WindowFocusChanged);
                    } else if (event.OverviewOpenedOrClosed) {
                        overviewActive = event.OverviewOpenedOrClosed.is_open;
                    }
                } catch (e) {
                    console.log("[NiriService] Event error:", e);
                }
            }
        }
    }

    function recollectWorkspaces(workspacesData) {
        const workspacesList = [];
        workspaceCache = {};

        for (const ws of workspacesData) {
            const wsData = {
                "id": ws.id,
                "idx": ws.idx,
                "name": ws.name || "",
                "output": ws.output || "",
                "isFocused": ws.is_focused === true,
                "isActive": ws.is_active === true,
                "isOccupied": ws.active_window_id ? true : false
            };
            workspacesList.push(wsData);
            workspaceCache[ws.id] = wsData;
        }

        workspacesList.sort((a, b) => {
            if (a.output !== b.output) return a.output.localeCompare(b.output);
            return a.idx - b.idx;
        });

        workspaces.clear();
        for (var i = 0; i < workspacesList.length; i++) {
            workspaces.append(workspacesList[i]);
        }

        workspaceChanged();
    }

    function getWindowData(win) {
        return {
            "id": win.id,
            "title": win.title || "",
            "appId": win.app_id || "",
            "workspaceId": win.workspace_id || -1,
            "isFocused": win.is_focused === true
        };
    }

    function recollectWindows(windowsData) {
        const windowsList = [];
        for (const win of windowsData) {
            windowsList.push(getWindowData(win));
        }

        windows = windowsList;
        windowListChanged();

        focusedWindowIndex = -1;
        for (var i = 0; i < windowsList.length; i++) {
            if (windowsList[i].isFocused) {
                focusedWindowIndex = i;
                break;
            }
        }
        activeWindowChanged();
    }

    function handleWindowOpenedOrChanged(eventData) {
        const windowData = eventData.window;
        const newWindow = getWindowData(windowData);
        const existingIndex = windows.findIndex(w => w.id === windowData.id);

        if (existingIndex >= 0) {
            windows[existingIndex] = newWindow;
        } else {
            windows.push(newWindow);
        }

        if (newWindow.isFocused) {
            focusedWindowIndex = windows.findIndex(w => w.id === windowData.id);
            activeWindowChanged();
        }
        windowListChanged();
    }

    function handleWindowClosed(eventData) {
        const windowId = eventData.id;
        const windowIndex = windows.findIndex(w => w.id === windowId);

        if (windowIndex >= 0) {
            if (windowIndex === focusedWindowIndex) {
                focusedWindowIndex = -1;
                activeWindowChanged();
            }
            windows.splice(windowIndex, 1);
            windowListChanged();
        }
    }

    function handleWindowFocusChanged(eventData) {
        const focusedId = eventData.id;

        if (focusedWindowIndex >= 0 && focusedWindowIndex < windows.length) {
            windows[focusedWindowIndex].isFocused = false;
        }

        if (focusedId) {
            const newIndex = windows.findIndex(w => w.id === focusedId);
            if (newIndex >= 0) {
                windows[newIndex].isFocused = true;
                focusedWindowIndex = newIndex;
            } else {
                focusedWindowIndex = -1;
            }
        } else {
            focusedWindowIndex = -1;
        }
        activeWindowChanged();
    }

    function switchToWorkspace(workspace) {
        Quickshell.execDetached(["niri", "msg", "action", "focus-workspace", workspace.idx.toString()]);
    }

    function focusWindow(window) {
        Quickshell.execDetached(["niri", "msg", "action", "focus-window", "--id", window.id.toString()]);
    }

    function closeWindow(window) {
        Quickshell.execDetached(["niri", "msg", "action", "close-window", "--id", window.id.toString()]);
    }

    function logout() {
        Quickshell.execDetached(["niri", "msg", "action", "quit", "--skip-confirmation"]);
    }
}
