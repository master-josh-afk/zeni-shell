pragma Singleton
import QtQuick
import "../../service" as Service

QtObject {
    id: theme

    // ========================================
    // Animation Settings
    // ========================================
    // Global animation toggle - when false, all durations return 0
    readonly property bool animationsEnabled: Service.SettingsService.enableAnimations
    
    // Animation durations - use these instead of hardcoded values
    readonly property int animFast: animationsEnabled ? 100 : 0
    readonly property int animNormal: animationsEnabled ? 150 : 0
    readonly property int animMedium: animationsEnabled ? 200 : 0
    readonly property int animSlow: animationsEnabled ? 250 : 0
    readonly property int animVerySlow: animationsEnabled ? 300 : 0
    

    // ========================================
    // Theme Mode Selection
    // ========================================
    // Now using ColorSchemeService for all theming (JSON-based schemes + dynamic wallpaper colors)
    // colorTheme is always "dynamic" to use ColorService properties
    property string currentTheme: "dynamic"

    // Is dynamic/wallpaper mode enabled? (vs predefined JSON scheme)
    property bool isDynamic: Service.SettingsService.useWallpaperColors
    property string fontFamily: Service.SettingsService.fontFamily
    property string iconFont: Service.SettingsService.iconFont

    // ========================================
    // Color Properties (all from ColorService)
    // ColorSchemeService handles both wallpaper extraction and JSON schemes
    // by writing to ColorService properties
    // ========================================

    // Primary colors
    readonly property color m3Primary: Service.ColorService.primary
    readonly property color m3OnPrimary: Service.ColorService.colorOnPrimary
    readonly property color m3PrimaryContainer: Service.ColorService.primaryContainer
    readonly property color m3OnPrimaryContainer: Service.ColorService.colorOnPrimaryContainer

    // Secondary colors
    readonly property color m3Secondary: Service.ColorService.secondary
    readonly property color m3OnSecondary: Service.ColorService.colorOnSecondary
    readonly property color m3SecondaryContainer: Service.ColorService.secondaryContainer
    readonly property color m3OnSecondaryContainer: Service.ColorService.colorOnSecondaryContainer

    // Tertiary colors
    readonly property color m3Tertiary: Service.ColorService.tertiary
    readonly property color m3OnTertiary: Service.ColorService.colorOnTertiary
    readonly property color m3TertiaryContainer: Service.ColorService.tertiaryContainer
    readonly property color m3OnTertiaryContainer: Service.ColorService.colorOnTertiaryContainer

    // Surface colors
    readonly property color m3Surface: Service.ColorService.surface
    readonly property color m3SurfaceDim: Service.ColorService.surfaceDim
    readonly property color m3SurfaceContainer: Service.ColorService.surfaceContainer
    readonly property color m3SurfaceContainerHigh: Service.ColorService.surfaceContainerHigh
    readonly property color m3SurfaceContainerHighest: Service.ColorService.surfaceContainerHighest
    readonly property color m3SurfaceVariant: Service.ColorService.surfaceVariant

    readonly property color m3OnSurface: Service.ColorService.colorOnSurface
    readonly property color m3OnSurfaceVariant: Service.ColorService.colorOnSurfaceVariant

    // Outline colors
    readonly property color m3Outline: "#879298"
    readonly property color m3OutlineVariant: Service.ColorService.outlineVariant

    // ========================================
    // Error Colors
    // ========================================

    readonly property color m3Error: "#FFB4AB"
    readonly property color m3OnError: "#690005"
    readonly property color m3ErrorContainer: "#93000A"
    readonly property color m3OnErrorContainer: "#FFDAD6"

    // ========================================
    // Extended Semantic Colors
    // ========================================

    // Success
    readonly property color m3Success: "#A8F5A2"
    readonly property color m3OnSuccess: "#0A3908"
    readonly property color m3SuccessContainer: "#145213"
    readonly property color m3OnSuccessContainer: "#C4F2BC"

    // Warning
    readonly property color m3Warning: "#FFD180"
    readonly property color m3OnWarning: "#452B00"
    readonly property color m3WarningContainer: "#624000"
    readonly property color m3OnWarningContainer: "#FFDDB3"

    // Info
    readonly property color m3Info: "#90CAF9"
    readonly property color m3OnInfo: "#003258"
    readonly property color m3InfoContainer: "#00497D"
    readonly property color m3OnInfoContainer: "#D1E4FF"

    // ========================================
    // Utility Functions
    // ========================================

    // Refresh dynamic colors from current wallpaper
    function refreshDynamicColors() {
        if (isDynamic) {
            Service.ColorService.refresh();
        }
    }

    // Get current scheme display name (for UI)
    function getThemeDisplayName() {
        if (Service.SettingsService.useWallpaperColors) {
            return "Dynamic";
        }
        return Service.SettingsService.predefinedScheme || "Custom";
    }

    // Get theme icon (for UI)
    function getThemeIcon() {
        if (Service.SettingsService.useWallpaperColors) {
            return "auto_awesome";
        }
        return "palette";
    }
}
