pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../wallpaper" as Wallpaper
import "../settings" as Settings
import "../../assets/terminal" as Terminal

// Color Service - manages the active color palette
// Colors come from either JSON schemes (via ColorSchemeService) or wallpaper extraction (matugen)
Singleton {
    id: colorService

    // Path to colors cache file
    readonly property string colorsFilePath: Quickshell.configDir + "/zenith/colors.json"

    // Active Material 3 palette
    property color primary: "#D0BCFF"
    property color colorOnPrimary: "#381E72"
    property color primaryContainer: "#4F378B"
    property color colorOnPrimaryContainer: "#EADDFF"

    property color secondary: "#CCC2DC"
    property color colorOnSecondary: "#332D41"
    property color secondaryContainer: "#4A4458"
    property color colorOnSecondaryContainer: "#E8DEF8"

    property color tertiary: "#EFB8C8"
    property color colorOnTertiary: "#492532"
    property color tertiaryContainer: "#633B48"
    property color colorOnTertiaryContainer: "#FFD8E4"

    property color surface: "#141218"
    property color surfaceDim: "#141218"
    property color surfaceContainer: "#211F26"
    property color surfaceContainerHigh: "#2B2930"
    property color surfaceContainerHighest: "#36343B"
    property color surfaceVariant: "#49454F"

    property color colorOnSurface: "#E6E0E9"
    property color colorOnSurfaceVariant: "#CAC4D0"

    property color outline: "#938F99"
    property color outlineVariant: "#49454F"

    // Status
    property bool isExtracting: false
    property bool hasExtractedColors: false
    property string lastExtractedWallpaper: ""
    property bool matugenAvailable: false

    // Signal when colors are updated
    signal colorsExtracted
    signal extractionFailed

    // Watch for wallpaper changes - only regenerate if using wallpaper colors
    Connections {
        target: Wallpaper.WallpaperService
        function onWallpaperPathChanged() {
            var newPath = Wallpaper.WallpaperService.wallpaperPath;
            if (newPath && newPath !== "" && newPath !== lastExtractedWallpaper) {
                if (Settings.SettingsService.useWallpaperColors) {
                    console.log("ColorService: Wallpaper changed, regenerating colors");
                    extractFromWallpaper(newPath);
                } else {
                    console.log("ColorService: Wallpaper changed but using predefined scheme, skipping");
                }
            }
        }
    }

    // Check if matugen is available
    Process {
        id: checkMatugenProcess
        command: ["which", "matugen"]
        
        stdout: SplitParser {
            onRead: data => {
                if (data.trim() !== "") {
                    colorService.matugenAvailable = true;
                    console.log("ColorService: Matugen found");
                }
            }
        }

        onExited: (code, status) => {
            if (code !== 0) {
                console.log("ColorService: Matugen not found, please install it");
                colorService.matugenAvailable = false;
            }
            colorService.initialize();
        }

        Component.onCompleted: running = true
    }

    // Initialize
    function initialize() {
        Terminal.TerminalThemeService.initialize();
        colorsReader.path = colorsFilePath;
    }

    // FileView to read colors.json
    FileView {
        id: colorsReader
        path: ""
        printErrors: false

        onLoaded: {
            try {
                var data = JSON.parse(text());
                if (data && data.wallpaperPath) {
                    var currentWallpaper = Wallpaper.WallpaperService.wallpaperPath;
                    if (data.wallpaperPath === currentWallpaper) {
                        console.log("ColorService: Loading cached colors for", currentWallpaper);
                        applyColorsFromJson(data);
                        return;
                    }
                }
            } catch (e) {
                console.log("ColorService: Failed to parse colors.json:", e);
            }
            
            var wp = Wallpaper.WallpaperService.wallpaperPath;
            if (wp && wp !== "" && Settings.SettingsService.useWallpaperColors) {
                extractFromWallpaper(wp);
            }
        }

        onLoadFailed: error => {
            console.log("ColorService: No cached colors");
            var wp = Wallpaper.WallpaperService.wallpaperPath;
            if (wp && wp !== "" && Settings.SettingsService.useWallpaperColors) {
                extractFromWallpaper(wp);
            }
        }
    }

    // FileView to write colors.json
    FileView {
        id: colorsWriter
        path: colorsFilePath
        printErrors: false

        JsonAdapter {
            id: colorsAdapter
            property string wallpaperPath: ""
            property string primary: ""
            property string colorOnPrimary: ""
            property string primaryContainer: ""
            property string colorOnPrimaryContainer: ""
            property string secondary: ""
            property string colorOnSecondary: ""
            property string secondaryContainer: ""
            property string colorOnSecondaryContainer: ""
            property string tertiary: ""
            property string colorOnTertiary: ""
            property string tertiaryContainer: ""
            property string colorOnTertiaryContainer: ""
            property string surface: ""
            property string surfaceDim: ""
            property string surfaceContainer: ""
            property string surfaceContainerHigh: ""
            property string surfaceContainerHighest: ""
            property string surfaceVariant: ""
            property string colorOnSurface: ""
            property string colorOnSurfaceVariant: ""
            property string outline: ""
            property string outlineVariant: ""
        }
    }

    // Extract colors from wallpaper
    function extractFromWallpaper(wallpaperPath) {
        if (!wallpaperPath || wallpaperPath === "") {
            console.log("ColorService: No wallpaper path provided");
            return;
        }

        if (!matugenAvailable) {
            console.log("ColorService: Matugen not available");
            extractionFailed();
            return;
        }

        console.log("ColorService: Extracting colors from", wallpaperPath);
        isExtracting = true;

        matugenProcess.wallpaperPath = wallpaperPath;
        matugenProcess.command = [
            "matugen",
            "image", wallpaperPath,
            "--mode", "dark",
            "--json", "hex"
        ];
        matugenProcess.running = true;
    }

    Process {
        id: matugenProcess
        property string output: ""
        property string wallpaperPath: ""

        stdout: SplitParser {
            onRead: data => {
                matugenProcess.output += data;
            }
        }

        onExited: (exitCode, exitStatus) => {
            colorService.isExtracting = false;
            if (exitCode === 0) {
                colorService.parseMatugenOutput(matugenProcess.output, matugenProcess.wallpaperPath);
                matugenProcess.output = "";
            } else {
                console.log("ColorService: Matugen extraction failed with code:", exitCode);
                colorService.extractionFailed();
                matugenProcess.output = "";
            }
        }
    }

    function parseMatugenOutput(output, wallpaperPath) {
        try {
            const data = JSON.parse(output);
            
            if (!data || !data.colors) {
                console.log("ColorService: Invalid matugen output format");
                extractionFailed();
                return;
            }

            applyMatugenColors(data.colors, wallpaperPath);
            
        } catch (e) {
            console.log("ColorService: Failed to parse matugen JSON:", e);
            extractionFailed();
        }
    }

    function applyMatugenColors(colors, wallpaperPath) {
        console.log("ColorService: Applying matugen colors");

        function getColor(colorObj) {
            if (!colorObj) return null;
            return colorObj.dark || colorObj.default || null;
        }

        // Primary
        var c = getColor(colors.primary);
        if (c) primary = c;
        c = getColor(colors.on_primary);
        if (c) colorOnPrimary = c;
        c = getColor(colors.primary_container);
        if (c) primaryContainer = c;
        c = getColor(colors.on_primary_container);
        if (c) colorOnPrimaryContainer = c;

        // Secondary
        c = getColor(colors.secondary);
        if (c) secondary = c;
        c = getColor(colors.on_secondary);
        if (c) colorOnSecondary = c;
        c = getColor(colors.secondary_container);
        if (c) secondaryContainer = c;
        c = getColor(colors.on_secondary_container);
        if (c) colorOnSecondaryContainer = c;

        // Tertiary
        c = getColor(colors.tertiary);
        if (c) tertiary = c;
        c = getColor(colors.on_tertiary);
        if (c) colorOnTertiary = c;
        c = getColor(colors.tertiary_container);
        if (c) tertiaryContainer = c;
        c = getColor(colors.on_tertiary_container);
        if (c) colorOnTertiaryContainer = c;

        // Surface
        c = getColor(colors.surface);
        if (c) surface = c;
        c = getColor(colors.surface_dim);
        if (c) surfaceDim = c;
        c = getColor(colors.surface_container);
        if (c) surfaceContainer = c;
        c = getColor(colors.surface_container_high);
        if (c) surfaceContainerHigh = c;
        c = getColor(colors.surface_container_highest);
        if (c) surfaceContainerHighest = c;
        c = getColor(colors.surface_variant);
        if (c) surfaceVariant = c;
        c = getColor(colors.on_surface);
        if (c) colorOnSurface = c;
        c = getColor(colors.on_surface_variant);
        if (c) colorOnSurfaceVariant = c;

        // Outline
        c = getColor(colors.outline);
        if (c) outline = c;
        c = getColor(colors.outline_variant);
        if (c) outlineVariant = c;

        lastExtractedWallpaper = wallpaperPath;
        hasExtractedColors = true;

        saveColorsToDisk(wallpaperPath);
        Terminal.TerminalThemeService.generateAllThemes();
        colorsExtracted();
    }

    function applyColorsFromJson(data) {
        if (data.primary) primary = data.primary;
        if (data.colorOnPrimary) colorOnPrimary = data.colorOnPrimary;
        if (data.primaryContainer) primaryContainer = data.primaryContainer;
        if (data.colorOnPrimaryContainer) colorOnPrimaryContainer = data.colorOnPrimaryContainer;

        if (data.secondary) secondary = data.secondary;
        if (data.colorOnSecondary) colorOnSecondary = data.colorOnSecondary;
        if (data.secondaryContainer) secondaryContainer = data.secondaryContainer;
        if (data.colorOnSecondaryContainer) colorOnSecondaryContainer = data.colorOnSecondaryContainer;

        if (data.tertiary) tertiary = data.tertiary;
        if (data.colorOnTertiary) colorOnTertiary = data.colorOnTertiary;
        if (data.tertiaryContainer) tertiaryContainer = data.tertiaryContainer;
        if (data.colorOnTertiaryContainer) colorOnTertiaryContainer = data.colorOnTertiaryContainer;

        if (data.surface) surface = data.surface;
        if (data.surfaceDim) surfaceDim = data.surfaceDim;
        if (data.surfaceContainer) surfaceContainer = data.surfaceContainer;
        if (data.surfaceContainerHigh) surfaceContainerHigh = data.surfaceContainerHigh;
        if (data.surfaceContainerHighest) surfaceContainerHighest = data.surfaceContainerHighest;
        if (data.surfaceVariant) surfaceVariant = data.surfaceVariant;
        if (data.colorOnSurface) colorOnSurface = data.colorOnSurface;
        if (data.colorOnSurfaceVariant) colorOnSurfaceVariant = data.colorOnSurfaceVariant;

        if (data.outline) outline = data.outline;
        if (data.outlineVariant) outlineVariant = data.outlineVariant;

        lastExtractedWallpaper = data.wallpaperPath || "";
        hasExtractedColors = true;

        Terminal.TerminalThemeService.generateAllThemes();
        colorsExtracted();
    }

    function saveColorsToDisk(wallpaperPath) {
        mkdirProcess.running = true;

        colorsAdapter.wallpaperPath = wallpaperPath;
        colorsAdapter.primary = primary.toString();
        colorsAdapter.colorOnPrimary = colorOnPrimary.toString();
        colorsAdapter.primaryContainer = primaryContainer.toString();
        colorsAdapter.colorOnPrimaryContainer = colorOnPrimaryContainer.toString();
        colorsAdapter.secondary = secondary.toString();
        colorsAdapter.colorOnSecondary = colorOnSecondary.toString();
        colorsAdapter.secondaryContainer = secondaryContainer.toString();
        colorsAdapter.colorOnSecondaryContainer = colorOnSecondaryContainer.toString();
        colorsAdapter.tertiary = tertiary.toString();
        colorsAdapter.colorOnTertiary = colorOnTertiary.toString();
        colorsAdapter.tertiaryContainer = tertiaryContainer.toString();
        colorsAdapter.colorOnTertiaryContainer = colorOnTertiaryContainer.toString();
        colorsAdapter.surface = surface.toString();
        colorsAdapter.surfaceDim = surfaceDim.toString();
        colorsAdapter.surfaceContainer = surfaceContainer.toString();
        colorsAdapter.surfaceContainerHigh = surfaceContainerHigh.toString();
        colorsAdapter.surfaceContainerHighest = surfaceContainerHighest.toString();
        colorsAdapter.surfaceVariant = surfaceVariant.toString();
        colorsAdapter.colorOnSurface = colorOnSurface.toString();
        colorsAdapter.colorOnSurfaceVariant = colorOnSurfaceVariant.toString();
        colorsAdapter.outline = outline.toString();
        colorsAdapter.outlineVariant = outlineVariant.toString();

        colorsWriter.path = "";
        colorsWriter.path = colorsFilePath;
        colorsWriter.writeAdapter();
        
        console.log("ColorService: Colors saved to", colorsFilePath);
    }

    Process {
        id: mkdirProcess
        command: ["mkdir", "-p", Quickshell.configDir + "/zenith"]
    }

    function refresh() {
        hasExtractedColors = false;
        lastExtractedWallpaper = "";
        var wp = Wallpaper.WallpaperService.wallpaperPath;
        if (wp && wp !== "") {
            extractFromWallpaper(wp);
        }
    }
}
