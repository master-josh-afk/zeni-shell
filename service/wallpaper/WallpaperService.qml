pragma Singleton
import QtQuick
import Qt.labs.settings
import Quickshell
import Quickshell.Io

QtObject {
    id: wallpaperService

    // ========================================
    // Properties
    // ========================================

    // Wallpaper path - synced with settings
    property string wallpaperPath: settings.wallpaperPath

    // Fit mode: "fill", "fit", "center", "tile", "stretch"
    property string fitMode: settings.fitMode

    // Transition type for swww: "simple", "fade", "wipe", "grow", "wave", "outer"
    property string transitionType: settings.transitionType

    // Transition duration in seconds
    property real transitionDuration: settings.transitionDuration

    // Backend: "swww", "swaybg", "auto"
    property string backend: settings.backend

    // Status
    property bool isApplying: false
    property string currentWallpaper: ""
    property bool swwwAvailable: false
    property bool swaybgAvailable: false

    // ========================================
    // Persistent Settings
    // ========================================

    property Settings settings: Settings {
        id: settings
        category: "WallpaperBackend"
        property string wallpaperPath: ""
        property string fitMode: "fill"
        property string transitionType: "fade"
        property real transitionDuration: 1.0
        property string backend: "auto"
    }

    // ========================================
    // Backend Detection
    // ========================================

    property Process checkSwww: Process {
        id: checkSwww
        command: ["which", "swww"]
        onExited: function (code, status) {
            wallpaperService.swwwAvailable = (code === 0);
            // After checking swww, check swaybg
            checkSwaybg.running = true;
        }
    }

    property Process checkSwaybg: Process {
        id: checkSwaybg
        command: ["which", "swaybg"]
        onExited: function (code, status) {
            wallpaperService.swaybgAvailable = (code === 0);
            // Initialize swww daemon if available and apply saved wallpaper
            if (wallpaperService.swwwAvailable) {
                initSwww.running = true;
            } else if (wallpaperService.wallpaperPath !== "") {
                wallpaperService.applyWallpaper();
            }
        }
    }

    // ========================================
    // swww Initialization
    // ========================================

    property Process initSwww: Process {
        id: initSwww
        command: ["swww-daemon"]
        onExited: function (code, status) {
            // Daemon may already be running, that's ok
            // Small delay then apply wallpaper
            initDelayTimer.start();
        }
    }

    property Timer initDelayTimer: Timer {
        id: initDelayTimer
        interval: 500
        repeat: false
        onTriggered: {
            if (wallpaperService.wallpaperPath !== "") {
                wallpaperService.applyWallpaper();
            }
        }
    }

    // ========================================
    // Wallpaper Application Processes
    // ========================================

    property Process swwwProcess: Process {
        id: swwwProcess
        onExited: function (code, status) {
            wallpaperService.isApplying = false;
            if (code === 0) {
                wallpaperService.currentWallpaper = wallpaperService.wallpaperPath;
            }
        }
    }

    property Process swaybgProcess: Process {
        id: swaybgProcess
        onExited: function (code, status) {
            wallpaperService.isApplying = false;
            if (code === 0) {
                wallpaperService.currentWallpaper = wallpaperService.wallpaperPath;
            }
        }
    }

    // Kill existing swaybg before starting new one
    property Process killSwaybg: Process {
        id: killSwaybg
        command: ["pkill", "-x", "swaybg"]
        onExited: function (code, status) {
            // Start new swaybg after killing old one
            swaybgDelayTimer.start();
        }
    }

    property Timer swaybgDelayTimer: Timer {
        id: swaybgDelayTimer
        interval: 100
        repeat: false
        onTriggered: {
            wallpaperService.startSwaybg();
        }
    }

    // ========================================
    // Functions
    // ========================================

    function setWallpaper(path: string) {
        if (path === "")
            return;
        wallpaperPath = path;
        settings.wallpaperPath = path;
        applyWallpaper();
    }

    function clearWallpaper() {
        wallpaperPath = "";
        settings.wallpaperPath = "";
        currentWallpaper = "";

        // Kill any running wallpaper processes
        killSwaybg.running = true;
    }

    function applyWallpaper() {
        if (wallpaperPath === "" || isApplying)
            return;
        isApplying = true;

        var useSwww = (backend === "swww" || (backend === "auto" && swwwAvailable));
        var useSwaybg = (backend === "swaybg" || (backend === "auto" && !swwwAvailable && swaybgAvailable));

        if (useSwww && swwwAvailable) {
            applyWithSwww();
        } else if (useSwaybg && swaybgAvailable) {
            killSwaybg.running = true;
        } else {
            console.warn("WallpaperService: No wallpaper backend available");
            isApplying = false;
        }
    }

    function applyWithSwww() {
        var transitionSteps = Math.round(transitionDuration * 60); // 60fps

        // Available transition types with their configurations
        var transitions = [
            { type: "fade", needsPos: false, needsAngle: false },
            { type: "wipe", needsPos: false, needsAngle: true },
            { type: "wave", needsPos: false, needsAngle: true },
            { type: "grow", needsPos: true, needsAngle: false },
            { type: "outer", needsPos: true, needsAngle: false },
            { type: "center", needsPos: false, needsAngle: false },
            { type: "random", needsPos: false, needsAngle: false },
            { type: "any", needsPos: false, needsAngle: false }
        ];

        // Pick a random transition
        var randomIndex = Math.floor(Math.random() * transitions.length);
        var selectedTransition = transitions[randomIndex];
        var activeTransition = selectedTransition.type;

        var args = [
            "img", wallpaperPath,
            "--transition-type", activeTransition,
            "--transition-duration", transitionDuration.toString(),
            "--transition-step", Math.max(1, Math.round(255 / transitionSteps)).toString(),
            "--transition-fps", "60"
        ];

        // Add random angle for wipe/wave transitions
        if (selectedTransition.needsAngle) {
            var randomAngle = Math.floor(Math.random() * 360);
            args.push("--transition-angle", randomAngle.toString());
        }

        // Add random position for grow/outer transitions
        if (selectedTransition.needsPos) {
            var positions = ["center", "top", "bottom", "left", "right", "top-left", "top-right", "bottom-left", "bottom-right"];
            var randomPos = positions[Math.floor(Math.random() * positions.length)];
            args.push("--transition-pos", randomPos);
        }

        // Map fit mode to swww resize mode
        var resizeMode = "crop"; // default for "fill"
        if (fitMode === "fit")
            resizeMode = "fit";
        else if (fitMode === "center")
            resizeMode = "no";
        else if (fitMode === "stretch")
            resizeMode = "fit";

        args.push("--resize", resizeMode);

        console.log("WallpaperService: Applying with transition:", activeTransition);
        swwwProcess.command = ["swww"].concat(args);
        swwwProcess.running = true;
    }

    function startSwaybg() {
        var modeMap = {
            "fill": "fill",
            "fit": "fit",
            "center": "center",
            "tile": "tile",
            "stretch": "stretch"
        };

        var mode = modeMap[fitMode] || "fill";

        swaybgProcess.command = ["swaybg", "-i", wallpaperPath, "-m", mode];
        swaybgProcess.running = true;
    }

    function setFitMode(mode: string) {
        fitMode = mode;
        settings.fitMode = mode;
        if (wallpaperPath !== "") {
            applyWallpaper();
        }
    }

    function setTransitionType(type: string) {
        transitionType = type;
        settings.transitionType = type;
    }

    function setTransitionDuration(duration: real) {
        transitionDuration = duration;
        settings.transitionDuration = duration;
    }

    function setBackend(newBackend: string) {
        backend = newBackend;
        settings.backend = newBackend;
        if (wallpaperPath !== "") {
            applyWallpaper();
        }
    }

    // ========================================
    // Initialization
    // ========================================

    Component.onCompleted: {
        // Check available backends
        checkSwww.running = true;
    }
}
