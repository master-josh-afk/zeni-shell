pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // GitHub repository configuration - CHANGE THESE FOR YOUR REPO
    readonly property string repoOwner: "YOUR_GITHUB_USERNAME"
    readonly property string repoName: "zenith-shell"
    readonly property string releasesApiUrl: `https://api.github.com/repos/${repoOwner}/${repoName}/releases/latest`
    readonly property string contributorsApiUrl: `https://api.github.com/repos/${repoOwner}/${repoName}/contributors?per_page=100`

    // Cache configuration
    readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/zenith-shell/"
    readonly property string cacheFile: cacheDir + "github.json"
    readonly property int updateFrequency: 60 * 60  // 1 hour in seconds

    // State
    property bool isInitialized: false
    property bool isFetching: false
    property string latestVersion: ""
    property string latestVersionUrl: ""
    property string releaseNotes: ""
    property var contributors: []
    property real lastFetchTimestamp: 0

    // Signals
    signal dataUpdated()
    signal fetchError(string message)

    readonly property alias data: adapter

    // ========================================
    // FileView for Cache Persistence
    // ========================================
    FileView {
        id: cacheFileView
        path: ""
        watchChanges: false
        printErrors: false
        adapter: adapter

        onLoaded: {
            if (!root.isInitialized) {
                root.isInitialized = true;
                loadFromCache();
            }
        }

        onLoadFailed: function(error) {
            if (error.toString().includes("No such file") || error === 2) {
                root.isInitialized = true;
                console.log("[GitHubService] No cache file, fetching fresh data");
                fetchFromGitHub();
            }
        }
    }

    JsonAdapter {
        id: adapter

        property string version: ""
        property string versionUrl: ""
        property string notes: ""
        property var contributors: []
        property real timestamp: 0
    }

    // ========================================
    // Initialization
    // ========================================
    function init() {
        console.log("[GitHubService] Initializing...");
        Quickshell.execDetached(["mkdir", "-p", cacheDir]);
        cacheFileView.path = cacheFile;
    }

    // ========================================
    // Load from Cache
    // ========================================
    function loadFromCache() {
        const now = Date.now() / 1000;  // Current time in seconds
        var needsRefetch = false;

        console.log("[GitHubService] Loading from cache, age:", 
            data.timestamp ? Math.round((now - data.timestamp) / 60) + " minutes" : "no cache");

        if (!data.timestamp || (now >= data.timestamp + updateFrequency)) {
            needsRefetch = true;
            console.log("[GitHubService] Cache expired, will fetch fresh data");
        }

        // Use cached data if available
        if (data.version) {
            root.latestVersion = data.version;
            root.latestVersionUrl = data.versionUrl || "";
            root.releaseNotes = data.notes || "";
        }
        if (data.contributors && data.contributors.length > 0) {
            root.contributors = data.contributors;
        }
        root.lastFetchTimestamp = data.timestamp || 0;

        if (needsRefetch) {
            fetchFromGitHub();
        } else {
            root.dataUpdated();
        }
    }

    // ========================================
    // Fetch from GitHub API
    // ========================================
    function fetchFromGitHub() {
        if (isFetching) {
            console.log("[GitHubService] Already fetching, skipping");
            return;
        }

        console.log("[GitHubService] Fetching from GitHub...");
        isFetching = true;
        versionProcess.running = true;
        contributorsProcess.running = true;
    }

    // ========================================
    // Save Cache
    // ========================================
    function saveCache() {
        data.timestamp = Date.now() / 1000;
        console.log("[GitHubService] Saving cache with timestamp:", data.timestamp);

        try {
            cacheFileView.writeAdapter();
            console.log("[GitHubService] Cache saved successfully");
        } catch (error) {
            console.error("[GitHubService] Failed to save cache:", error);
        }
    }

    // ========================================
    // Check if both fetches are complete
    // ========================================
    function checkFetchComplete() {
        if (!versionProcess.running && !contributorsProcess.running) {
            isFetching = false;

            if (versionProcess.succeeded || contributorsProcess.succeeded) {
                saveCache();
                root.dataUpdated();
                console.log("[GitHubService] Data fetch complete");
            } else if (versionProcess.rateLimited || contributorsProcess.rateLimited) {
                console.warn("[GitHubService] Rate limited, using cached data");
                root.fetchError("GitHub API rate limited. Try again later.");
            } else {
                console.warn("[GitHubService] Fetch failed, using cached data");
                root.fetchError("Failed to fetch from GitHub");
            }

            // Reset flags
            versionProcess.succeeded = false;
            versionProcess.rateLimited = false;
            contributorsProcess.succeeded = false;
            contributorsProcess.rateLimited = false;
        }
    }

    // ========================================
    // Force Refresh
    // ========================================
    function refresh() {
        data.timestamp = 0;
        fetchFromGitHub();
    }

    // ========================================
    // Version Fetch Process
    // ========================================
    Process {
        id: versionProcess

        property bool succeeded: false
        property bool rateLimited: false

        command: ["curl", "-s", root.releasesApiUrl]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const response = text;
                    if (response && response.trim()) {
                        const json = JSON.parse(response);
                        if (json.tag_name) {
                            root.data.version = json.tag_name;
                            root.data.versionUrl = json.html_url || "";
                            root.data.notes = json.body || "";
                            root.latestVersion = json.tag_name;
                            root.latestVersionUrl = json.html_url || "";
                            root.releaseNotes = json.body || "";
                            versionProcess.succeeded = true;
                            console.log("[GitHubService] Latest version:", json.tag_name);
                        } else if (json.message) {
                            if (json.message.includes("rate limit")) {
                                versionProcess.rateLimited = true;
                                console.warn("[GitHubService] Rate limited");
                            } else {
                                console.warn("[GitHubService] API error:", json.message);
                            }
                        }
                    }
                } catch (e) {
                    console.error("[GitHubService] Failed to parse version response:", e);
                }
                checkFetchComplete();
            }
        }
    }

    // ========================================
    // Contributors Fetch Process
    // ========================================
    Process {
        id: contributorsProcess

        property bool succeeded: false
        property bool rateLimited: false

        command: ["curl", "-s", root.contributorsApiUrl]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const response = text;
                    if (response && response.trim()) {
                        const json = JSON.parse(response);
                        if (Array.isArray(json)) {
                            root.data.contributors = json;
                            root.contributors = json;
                            contributorsProcess.succeeded = true;
                            console.log("[GitHubService] Contributors fetched:", json.length);
                        } else if (json.message) {
                            if (json.message.includes("rate limit")) {
                                contributorsProcess.rateLimited = true;
                            } else {
                                console.warn("[GitHubService] API error:", json.message);
                            }
                        }
                    }
                } catch (e) {
                    console.error("[GitHubService] Failed to parse contributors:", e);
                }
                checkFetchComplete();
            }
        }
    }
}
