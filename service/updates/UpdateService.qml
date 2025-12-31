pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // ========================================
    // Version Configuration - UPDATE THESE
    // ========================================
    readonly property string baseVersion: "1.0.0"
    readonly property bool isDevelopment: true
    readonly property string developmentSuffix: "-dev"
    readonly property string currentVersion: `v${isDevelopment ? baseVersion + developmentSuffix : baseVersion}`

    // ========================================
    // State Properties
    // ========================================
    property bool initialized: false
    property bool updateAvailable: false
    property string latestVersion: ""
    property string releaseUrl: ""
    property string releaseNotes: ""
    property string lastSeenVersion: ""
    property bool stateLoaded: false

    // Config paths
    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/zenith-shell/"
    readonly property string stateFile: configDir + "update-state.json"

    // ========================================
    // Signals
    // ========================================
    signal updateFound(string fromVersion, string toVersion)
    signal changelogReady(string version, string notes)

    // ========================================
    // FileView for State Persistence
    // ========================================
    FileView {
        id: stateFileView
        path: ""
        watchChanges: false
        printErrors: false
        adapter: stateAdapter

        onLoaded: {
            root.lastSeenVersion = stateAdapter.lastSeenVersion || "";
            root.stateLoaded = true;
            console.log("[UpdateService] State loaded, last seen:", root.lastSeenVersion);
        }

        onLoadFailed: function(error) {
            if (error.toString().includes("No such file") || error === 2) {
                console.log("[UpdateService] No state file, creating new");
                stateAdapter.lastSeenVersion = "";
                stateFileView.writeAdapter();
            }
            root.stateLoaded = true;
        }
    }

    JsonAdapter {
        id: stateAdapter
        property string lastSeenVersion: ""
    }

    // ========================================
    // Initialization
    // ========================================
    function init() {
        if (initialized) return;
        initialized = true;

        console.log("[UpdateService] Current version:", currentVersion);
        Quickshell.execDetached(["mkdir", "-p", configDir]);
        stateFileView.path = stateFile;
    }

    // ========================================
    // Check for Updates (call after GitHubService fetches)
    // ========================================
    function checkForUpdates(latestVer, url, notes) {
        if (!latestVer) return;

        root.latestVersion = latestVer;
        root.releaseUrl = url || "";
        root.releaseNotes = notes || "";

        // Compare versions
        const comparison = compareVersions(currentVersion, latestVer);
        
        if (comparison < 0) {
            // Current version is older than latest
            root.updateAvailable = true;
            console.log("[UpdateService] Update available:", currentVersion, "->", latestVer);
            root.updateFound(currentVersion, latestVer);
        } else {
            root.updateAvailable = false;
            console.log("[UpdateService] Already on latest version");
        }
    }

    // ========================================
    // Show Changelog if Version Changed
    // ========================================
    function showChangelogIfNeeded() {
        if (!stateLoaded || !latestVersion) return;

        // If this is first run or version changed since last seen
        if (lastSeenVersion !== currentVersion) {
            console.log("[UpdateService] Version changed from", lastSeenVersion, "to", currentVersion);
            root.changelogReady(currentVersion, releaseNotes);
        }
    }

    // ========================================
    // Mark Current Version as Seen
    // ========================================
    function markVersionSeen() {
        lastSeenVersion = currentVersion;
        stateAdapter.lastSeenVersion = currentVersion;
        saveState();
    }

    // ========================================
    // Save State
    // ========================================
    function saveState() {
        try {
            stateFileView.writeAdapter();
            console.log("[UpdateService] State saved");
        } catch (error) {
            console.error("[UpdateService] Failed to save state:", error);
        }
    }

    // ========================================
    // Version Comparison Utilities
    // ========================================
    function normalizeVersion(version) {
        if (!version) return "";
        // Remove 'v' prefix and any suffix like -dev, -git
        return version.replace(/^v/, "").replace(/-.*$/, "");
    }

    function parseVersionParts(version) {
        const clean = normalizeVersion(version);
        if (!clean) return [];
        return clean.split(/[^0-9]+/)
            .filter(part => part.length > 0)
            .map(part => parseInt(part));
    }

    function compareVersions(a, b) {
        // Returns: -1 if a < b, 0 if a == b, 1 if a > b
        if (a === b) return 0;
        
        const partsA = parseVersionParts(a);
        const partsB = parseVersionParts(b);
        const length = Math.max(partsA.length, partsB.length);

        for (var i = 0; i < length; i++) {
            const valA = partsA[i] || 0;
            const valB = partsB[i] || 0;
            if (valA > valB) return 1;
            if (valA < valB) return -1;
        }
        return 0;
    }

    // ========================================
    // Open Release Page in Browser
    // ========================================
    function openReleasePage() {
        if (releaseUrl) {
            Quickshell.execDetached(["xdg-open", releaseUrl]);
        }
    }

    // ========================================
    // Format Release Notes for Display
    // ========================================
    function formatReleaseNotes(notes) {
        if (!notes) return [];
        
        // Split by lines and filter out empty ones
        return notes.split(/\r?\n/)
            .map(line => line.trim())
            .filter(line => line.length > 0);
    }
}
