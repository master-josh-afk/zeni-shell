pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../settings" as Settings
import "../theme" as Theme

Singleton {
    id: root

    property var schemes: []
    property var schemeColors: ({})  // Cache of scheme name -> mPrimary color
    property bool scanning: false
    property string schemesDirectory: Quickshell.shellDir + "/assets/colorschemes"
    property string downloadedSchemesDirectory: Settings.SettingsService.configDir + "colorschemes"

    signal schemeApplied(string schemeName)
    signal schemesLoaded()
    
    function getSchemeColor(schemeName) {
        return schemeColors[schemeName] || "#888888";
    }
    
    function loadSchemeColors() {
        var newColors = {};
        for (var i = 0; i < schemes.length; i++) {
            var path = schemes[i];
            var name = getBasename(path);
            colorReaderComponent.createObject(root, { schemePath: path, schemeName: name });
        }
    }
    
    Component {
        id: colorReaderComponent
        
        FileView {
            id: colorReader
            property string schemePath: ""
            property string schemeName: ""
            path: schemePath
            printErrors: false
            
            onLoaded: {
                try {
                    var data = JSON.parse(text());
                    var primary = "#888888";
                    
                    if (data.dark && data.dark.mPrimary) {
                        primary = data.dark.mPrimary;
                    } else if (data.mPrimary) {
                        primary = data.mPrimary;
                    }
                    
                    var colors = root.schemeColors;
                    colors[schemeName] = primary;
                    root.schemeColors = colors;
                } catch (e) {
                    console.log("[ColorSchemeService] Error reading colors for:", schemeName);
                }
                colorReader.destroy();
            }
            
            onLoadFailed: {
                colorReader.destroy();
            }
        }
    }

    function init() {
        console.log("[ColorSchemeService] Service started");
        loadColorSchemes();
    }

    function loadColorSchemes() {
        console.log("[ColorSchemeService] Loading color schemes...");
        scanning = true;
        schemes = [];
        
        Quickshell.execDetached(["mkdir", "-p", downloadedSchemesDirectory]);
        
        findProcess.command = ["find", schemesDirectory, downloadedSchemesDirectory, "-name", "*.json", "-type", "f"];
        findProcess.running = true;
    }

    function getBasename(path) {
        if (!path) return "";
        var chunks = path.split("/");
        var filename = chunks[chunks.length - 1];
        return filename.replace(".json", "");
    }

    function resolveSchemePath(nameOrPath) {
        if (!nameOrPath) return "";
        if (nameOrPath.indexOf("/") !== -1) return nameOrPath;
        
        var schemeName = nameOrPath.replace(".json", "");
        
        for (var i = 0; i < schemes.length; i++) {
            if (schemes[i].indexOf("/" + schemeName + ".json") !== -1 || 
                schemes[i].indexOf("/" + schemeName + "/" + schemeName + ".json") !== -1) {
                return schemes[i];
            }
        }
        
        return schemesDirectory + "/" + schemeName + ".json";
    }

    function applyScheme(nameOrPath) {
        var filePath = resolveSchemePath(nameOrPath);
        console.log("[ColorSchemeService] Applying scheme:", filePath);
        schemeReader.path = "";
        schemeReader.path = filePath;
    }

    function setPredefinedScheme(schemeName) {
        console.log("[ColorSchemeService] Setting predefined scheme:", schemeName);
        
        var resolvedPath = resolveSchemePath(schemeName);
        var basename = getBasename(schemeName);
        
        var schemeExists = false;
        for (var i = 0; i < schemes.length; i++) {
            if (getBasename(schemes[i]) === basename) {
                schemeExists = true;
                break;
            }
        }
        
        if (schemeExists) {
            // Apply colors first, then save settings after colors are loaded
            pendingScheme = basename;
            applyScheme(schemeName);
        } else {
            console.log("[ColorSchemeService] Scheme not found:", schemeName);
        }
    }
    
    // Pending scheme to save after colors are applied
    property string pendingScheme: ""

    function useWallpaperColors() {
        console.log("[ColorSchemeService] Switching to wallpaper colors");
        Settings.SettingsService.setUseWallpaperColors(true);
        Settings.SettingsService.setPredefinedScheme("");
        Theme.ColorService.refresh();
    }

    // Cycle to next color scheme (for Dashboard toggle)
    function nextScheme() {
        if (schemes.length === 0) return;
        
        // Build list: Dynamic (wallpaper) + all JSON schemes
        var schemeNames = schemes.map(function(path) { return getBasename(path); });
        
        if (Settings.SettingsService.useWallpaperColors) {
            // Currently on Dynamic, go to first scheme
            if (schemeNames.length > 0) {
                setPredefinedScheme(schemeNames[0]);
            }
        } else {
            // Find current scheme index
            var currentScheme = Settings.SettingsService.predefinedScheme;
            var currentIndex = schemeNames.indexOf(currentScheme);
            
            if (currentIndex === -1 || currentIndex >= schemeNames.length - 1) {
                // Last scheme or not found, go back to Dynamic
                useWallpaperColors();
            } else {
                // Go to next scheme
                setPredefinedScheme(schemeNames[currentIndex + 1]);
            }
        }
    }

    // Get current scheme display name
    function getCurrentSchemeName() {
        if (Settings.SettingsService.useWallpaperColors) {
            return "Dynamic";
        }
        return Settings.SettingsService.predefinedScheme || "Custom";
    }

    Process {
        id: findProcess
        running: false

        onExited: function(exitCode) {
            if (exitCode === 0) {
                var output = stdout.text.trim();
                var files = output.split('\n').filter(function(line) {
                    return line.length > 0 && line.endsWith(".json");
                });
                files.sort(function(a, b) {
                    var nameA = root.getBasename(a).toLowerCase();
                    var nameB = root.getBasename(b).toLowerCase();
                    return nameA.localeCompare(nameB);
                });
                root.schemes = files;
                root.scanning = false;
                console.log("[ColorSchemeService] Found", root.schemes.length, "schemes");
                
                // Load primary colors for each scheme
                root.loadSchemeColors();
                
                root.schemesLoaded();
                
                var stored = Settings.SettingsService.predefinedScheme;
                if (stored && !Settings.SettingsService.useWallpaperColors) {
                    root.applyScheme(stored);
                }
            } else {
                console.log("[ColorSchemeService] Failed to find color scheme files");
                root.schemes = [];
                root.scanning = false;
            }
        }

        stdout: StdioCollector {}
        stderr: StdioCollector {}
    }

    FileView {
        id: schemeReader
        printErrors: false
        
        onLoaded: {
            try {
                var data = JSON.parse(text());
                var variant = data;
                
                if (data && (data.dark || data.light)) {
                    if (Settings.SettingsService.darkMode) {
                        variant = data.dark || data.light;
                    } else {
                        variant = data.light || data.dark;
                    }
                }
                
                applyColorsToService(variant);
                console.log("[ColorSchemeService] Applied scheme:", root.getBasename(path));
                
                // Now save settings after colors are applied
                if (root.pendingScheme !== "") {
                    Settings.SettingsService.setPredefinedScheme(root.pendingScheme);
                    Settings.SettingsService.setUseWallpaperColors(false);
                    root.pendingScheme = "";
                }
                
                root.schemeApplied(root.getBasename(path));
                
            } catch (e) {
                console.log("[ColorSchemeService] Failed to parse scheme JSON:", path, e);
                root.pendingScheme = "";
            }
        }
        
        onLoadFailed: function(error) {
            console.log("[ColorSchemeService] Failed to load scheme file:", error);
            root.pendingScheme = "";
        }
    }

    function applyColorsToService(colors) {
        if (!colors) return;
        
        function pick(key1, key2, fallback) {
            return colors[key1] || colors[key2] || fallback;
        }
        
        // Primary colors
        Theme.ColorService.primary = pick("mPrimary", "primary", Theme.ColorService.primary);
        Theme.ColorService.colorOnPrimary = pick("mOnPrimary", "onPrimary", Theme.ColorService.colorOnPrimary);
        Theme.ColorService.primaryContainer = pick("mPrimaryContainer", "primaryContainer", Theme.ColorService.primaryContainer);
        Theme.ColorService.colorOnPrimaryContainer = pick("mOnPrimaryContainer", "onPrimaryContainer", Theme.ColorService.colorOnPrimaryContainer);
        
        // Secondary colors
        Theme.ColorService.secondary = pick("mSecondary", "secondary", Theme.ColorService.secondary);
        Theme.ColorService.colorOnSecondary = pick("mOnSecondary", "onSecondary", Theme.ColorService.colorOnSecondary);
        Theme.ColorService.secondaryContainer = pick("mSecondaryContainer", "secondaryContainer", Theme.ColorService.secondaryContainer);
        Theme.ColorService.colorOnSecondaryContainer = pick("mOnSecondaryContainer", "onSecondaryContainer", Theme.ColorService.colorOnSecondaryContainer);
        
        // Tertiary colors
        Theme.ColorService.tertiary = pick("mTertiary", "tertiary", Theme.ColorService.tertiary);
        Theme.ColorService.colorOnTertiary = pick("mOnTertiary", "onTertiary", Theme.ColorService.colorOnTertiary);
        Theme.ColorService.tertiaryContainer = pick("mTertiaryContainer", "tertiaryContainer", Theme.ColorService.tertiaryContainer);
        Theme.ColorService.colorOnTertiaryContainer = pick("mOnTertiaryContainer", "onTertiaryContainer", Theme.ColorService.colorOnTertiaryContainer);
        
        // Surface colors
        Theme.ColorService.surface = pick("mSurface", "surface", Theme.ColorService.surface);
        Theme.ColorService.surfaceDim = pick("mSurfaceDim", "surfaceDim", Theme.ColorService.surfaceDim);
        Theme.ColorService.surfaceContainer = pick("mSurfaceContainer", "surfaceContainer", Theme.ColorService.surfaceContainer);
        Theme.ColorService.surfaceContainerHigh = pick("mSurfaceContainerHigh", "surfaceContainerHigh", Theme.ColorService.surfaceContainerHigh);
        Theme.ColorService.surfaceContainerHighest = pick("mSurfaceContainerHighest", "surfaceContainerHighest", Theme.ColorService.surfaceContainerHighest);
        Theme.ColorService.surfaceVariant = pick("mSurfaceVariant", "surfaceVariant", Theme.ColorService.surfaceVariant);
        Theme.ColorService.colorOnSurface = pick("mOnSurface", "onSurface", Theme.ColorService.colorOnSurface);
        Theme.ColorService.colorOnSurfaceVariant = pick("mOnSurfaceVariant", "onSurfaceVariant", Theme.ColorService.colorOnSurfaceVariant);
        
        // Outline colors
        Theme.ColorService.outline = pick("mOutline", "outline", Theme.ColorService.outline);
        Theme.ColorService.outlineVariant = pick("mOutlineVariant", "outlineVariant", Theme.ColorService.outlineVariant);
        
        Theme.ColorService.hasExtractedColors = true;
        Theme.ColorService.colorsExtracted();
    }

    Connections {
        target: Settings.SettingsService.data.colorScheme
        
        function onDarkModeChanged() {
            console.log("[ColorSchemeService] Dark mode changed to:", Settings.SettingsService.darkMode);
            if (!Settings.SettingsService.useWallpaperColors && Settings.SettingsService.predefinedScheme) {
                root.applyScheme(Settings.SettingsService.predefinedScheme);
            }
        }
    }
}
