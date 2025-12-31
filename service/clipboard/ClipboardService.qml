pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Clipboard history manager using cliphist
Singleton {
    id: root

    // Public API
    property bool active: cliphistAvailable
    property bool loading: false
    property var history: [] // [{id, preview, isImage}]

    // Check if cliphist is available on the system
    property bool cliphistAvailable: false
    property bool dependencyChecked: false

    // Watchers for clipboard
    property bool watchersStarted: false

    signal historyUpdated()

    // Check if cliphist is available


    // Check dependency availability
    function checkCliphistAvailability() {
        if (dependencyChecked) return;
        dependencyCheckProcess.running = true;
    }

    // Process to check if cliphist is available
    Process {
        id: dependencyCheckProcess
        command: ["which", "cliphist"]
        stdout: SplitParser {
            onRead: data => {
                // If we get output, cliphist exists
            }
        }
        onExited: (exitCode, exitStatus) => {
            root.dependencyChecked = true;
            if (exitCode === 0) {
                root.cliphistAvailable = true;
                startWatchers();
                list();
            } else {
                root.cliphistAvailable = false;
                console.log("ClipboardService: cliphist not found. Install with: sudo pacman -S cliphist");
            }
        }
    }

    // Fallback: periodically refresh list
    Timer {
        interval: 2000
        repeat: true
        running: root.active
        onTriggered: list()
    }

    // List process
    Process {
        id: listProc
        command: ["cliphist", "list"]
        property string buffer: ""
        
        stdout: SplitParser {
            onRead: data => {
                listProc.buffer += data + "\n";
            }
        }
        
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                root.loading = false;
                return;
            }
            
            var lines = listProc.buffer.trim().split('\n');
            var parsed = [];
            
            for (var i = 0; i < lines.length; i++) {
                var line = lines[i];
                if (line.length === 0) continue;
                
                // cliphist format: "<id>\t<preview>"
                var tabIndex = line.indexOf('\t');
                var id = "";
                var preview = "";
                
                if (tabIndex > -1) {
                    id = line.substring(0, tabIndex);
                    preview = line.substring(tabIndex + 1);
                } else {
                    // Try space-separated format
                    var match = line.match(/^(\d+)\s+(.+)$/);
                    if (match) {
                        id = match[1];
                        preview = match[2];
                    } else {
                        continue;
                    }
                }
                
                var lower = preview.toLowerCase();
                var isImage = lower.indexOf("[image]") !== -1 || lower.indexOf("binary data") !== -1;
                
                parsed.push({
                    "id": id,
                    "preview": preview,
                    "isImage": isImage,
                    "imagePath": root.imageCache[id] || ""
                });
            }
            
            root.history = parsed;
            root.loading = false;
            listProc.buffer = "";
            root.historyUpdated();
        }
    }

    // Copy process
    Process {
        id: copyProc
        running: false
    }

    // Delete process
    Process {
        id: deleteProc
        running: false
        onExited: (exitCode, exitStatus) => {
            Qt.callLater(function() { root.list(); });
        }
    }

    // Image Cache
    property string cachePath: "/tmp/quickshell_cliphist_cache"
    property var imageCache: ({})
    property var imageQueue: []
    property string processingId: ""

    Component.onCompleted: {
        checkCliphistAvailability();
        Quickshell.execDetached(["mkdir", "-p", root.cachePath]);
    }

    function requestImage(id) {
        if (!cliphistAvailable) return;
        if (imageCache[id]) return; // Already cached
        if (imageQueue.indexOf(id) !== -1) return; // Already queued
        if (processingId === id) return; // Currently processing

        imageQueue.push(id);
        processNextImage();
    }

    function processNextImage() {
        if (imageLoader.running || imageQueue.length === 0) return;
        
        var id = imageQueue.shift();
        root.processingId = id;
        
        // Use a file extension so Qt Image can guess format if needed, though usually binary data works if headers are there. 
        // using .png as generic safe bet for wl-paste images usually
        var path = root.cachePath + "/" + id;
        
        imageLoader.command = ["sh", "-c", "cliphist decode " + id + " > " + path];
        imageLoader.running = true;
    }

    Process {
        id: imageLoader
        running: false
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0 && root.processingId !== "") {
                var id = root.processingId;
                var path = "file://" + root.cachePath + "/" + id;
                root.imageCache[id] = path;
                
                // Update history item if it exists
                var hist = root.history;
                var updated = false;
                for (var i = 0; i < hist.length; i++) {
                    if (hist[i].id === id) {
                        hist[i].imagePath = path;
                        updated = true;
                        break;
                    }
                }
                if (updated) {
                    root.history = []; // Force refresh
                    root.history = hist;
                    root.historyUpdated();
                }
            }
            root.processingId = "";
            processNextImage();
        }
    }

    // Long-running watchers to feed cliphist DB
    Process {
        id: watchText
        command: ["wl-paste", "--type", "text", "--watch", "cliphist", "store"]
        running: false
        onExited: (exitCode, exitStatus) => {
            // Auto-restart if watcher dies
            if (root.watchersStarted) {
                Qt.callLater(function() { watchText.running = true; });
            }
        }
    }
    
    Process {
        id: watchImage
        command: ["wl-paste", "--type", "image", "--watch", "cliphist", "store"]
        running: false
        onExited: (exitCode, exitStatus) => {
            if (root.watchersStarted) {
                Qt.callLater(function() { watchImage.running = true; });
            }
        }
    }

    function startWatchers() {
        if (!root.active || watchersStarted || !root.cliphistAvailable) return;
        watchersStarted = true;
        watchText.running = true;
        watchImage.running = true;
    }

    function stopWatchers() {
        if (!watchersStarted) return;
        watchText.running = false;
        watchImage.running = false;
        watchersStarted = false;
    }

    function list() {
        if (!root.cliphistAvailable) return;
        if (listProc.running) return;
        loading = true;
        listProc.buffer = "";
        listProc.running = true;
    }

    function copyToClipboard(id: string): void {
        if (!root.cliphistAvailable) return;
        // decode and pipe to wl-copy
        copyProc.command = ["sh", "-c", "cliphist decode " + id + " | wl-copy"];
        copyProc.running = true;
    }

    function deleteItem(id: string): void {
        if (!root.cliphistAvailable) return;
        if (deleteProc.running) return;
        deleteProc.command = ["sh", "-c", "echo " + id + " | cliphist delete"];
        deleteProc.running = true;
    }

    function clearHistory(): void {
        if (!root.cliphistAvailable) return;
        Quickshell.execDetached(["cliphist", "wipe"]);
        Qt.callLater(function() { root.list(); });
    }
}
