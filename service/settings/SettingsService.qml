pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // ========================================
    // Settings State
    // ========================================
    property bool isLoaded: false
    property bool directoriesCreated: false

    // Settings file location
    readonly property string shellName: "zenith-shell"
    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/" + shellName + "/"
    readonly property string settingsFile: configDir + "settings.json"

    // Signal emitted when settings are loaded
    signal settingsLoaded
    signal settingsSaved

    // ========================================
    // Direct Data Access
    // ========================================
    readonly property alias data: adapter

    // ========================================
    // Convenience Properties (backward compatibility)
    // ========================================

    // User Profile
    property string userName: adapter.user.userName
    property string userIcon: adapter.user.userIcon
    property string userIconType: adapter.user.userIconType

    // Bar Settings
    property string barStyle: adapter.bar.barStyle
    property bool isPill: barStyle === "pill"
    property bool isIslands: barStyle === "islands"
    property string workspaceStyle: adapter.bar.workspaceStyle
    property string workspaceLabelStyle: adapter.bar.workspaceLabelStyle
    property string systemMonitorStyle: adapter.bar.systemMonitorStyle
    property string dashboardIcon: adapter.bar.dashboardIcon
    property string barPosition: adapter.bar.barPosition
    property int barHeight: adapter.bar.barHeight
    property bool barFloating: adapter.bar.barFloating
    property int barMargin: adapter.bar.barMargin
    property real barOpacity: adapter.bar.barOpacity
    property bool barShowBorder: adapter.bar.barShowBorder
    property bool barEditMode: false
    // Widget/Capsule background (for islands effect)
    property bool showWidgetBackground: adapter.bar.showWidgetBackground
    property real widgetBackgroundOpacity: adapter.bar.widgetBackgroundOpacity

    // ========================================
    // Bar Widget Configuration
    // ========================================
    // Available widgets with their metadata
    readonly property var availableWidgets: [
        {
            id: "workspaces",
            name: "Workspaces",
            icon: "space_dashboard",
            description: "Workspace indicator",
            section: "left"
        },
        {
            id: "clock",
            name: "Clock",
            icon: "schedule",
            description: "Date & time display",
            section: "left"
        },
        {
            id: "activeWindow",
            name: "Active Window",
            icon: "web_asset",
            description: "Current window title",
            section: "left"
        },
        {
            id: "systemMonitor",
            name: "System Monitor",
            icon: "monitoring",
            description: "CPU & RAM usage",
            section: "left"
        },
        {
            id: "music",
            name: "Media Player",
            icon: "music_note",
            description: "Music controls",
            section: "left"
        },
        {
            id: "centerDisplay",
            name: "Center Display",
            icon: "view_agenda",
            description: "Combined clock & window",
            section: "center"
        },
        {
            id: "wifi",
            name: "WiFi",
            icon: "wifi",
            description: "Network status",
            section: "right"
        },
        {
            id: "bluetooth",
            name: "Bluetooth",
            icon: "bluetooth",
            description: "Bluetooth devices",
            section: "right"
        },
        {
            id: "volume",
            name: "Volume",
            icon: "volume_up",
            description: "Audio controls",
            section: "right"
        },
        {
            id: "battery",
            name: "Battery",
            icon: "battery_full",
            description: "Battery status",
            section: "right"
        },
        {
            id: "dashboard",
            name: "Dashboard",
            icon: "dashboard",
            description: "Quick settings",
            section: "right"
        },
        {
            id: "notification",
            name: "Notifications",
            icon: "notifications",
            description: "Notification center",
            section: "right"
        },
        {
            id: "clipboard",
            name: "Clipboard",
            icon: "content_paste",
            description: "Clipboard history",
            section: "right"
        },
        {
            id: "screenRecorder",
            name: "Screen Recorder",
            icon: "videocam",
            description: "Record screen",
            section: "right"
        },
        {
            id: "systemTray",
            name: "System Tray",
            icon: "dock",
            description: "Background apps & system tray",
            section: "left"
        }
    ]

    // Widget lists
    property var leftWidgets: adapter.widgets.left
    property var centerWidgets: adapter.widgets.center
    property var rightWidgets: adapter.widgets.right

    // Appearance
    property string theme: adapter.appearance.theme
    property string accentColor: adapter.appearance.accentColor
    property int cornerRadius: adapter.appearance.cornerRadius
    property bool enableAnimations: adapter.appearance.enableAnimations
    property bool enableBlur: adapter.appearance.enableBlur
    property string fontFamily: adapter.appearance.fontFamily
    property string iconFont: adapter.appearance.iconFont
    property bool use24HourFormat: adapter.appearance.use24HourFormat

    // Screen & Lock
    property bool screenTimeoutEnabled: adapter.screen.timeoutEnabled
    property int screenTimeoutMinutes: adapter.screen.timeoutMinutes
    property bool lockOnTimeout: adapter.screen.lockOnTimeout
    property bool lockOnSuspend: adapter.screen.lockOnSuspend

    // Notifications
    property bool doNotDisturb: adapter.notifications.doNotDisturb
    property bool showPreviews: adapter.notifications.showPreviews
    property int notificationTimeout: adapter.notifications.notificationTimeout

    // Wallpaper
    property string wallpaperPath: adapter.wallpaper.wallpaperPath
    property bool wallpaperOverviewEnabled: adapter.wallpaper.overviewEnabled

    // Location
    property string locationName: adapter.location.name
    property bool weatherEnabled: adapter.location.weatherEnabled

    // Night Light
    property bool nightLightEnabled: adapter.nightLight.enabled
    property int nightLightTemp: adapter.nightLight.nightTemp
    property int dayLightTemp: adapter.nightLight.dayTemp
    property bool nightLightAuto: adapter.nightLight.autoSchedule

    // System Monitor
    property bool sysMonitorUseColors: adapter.systemMonitor.useColors
    property color sysMonitorNormalColor: adapter.systemMonitor.normalColor
    property color sysMonitorWarningColor: adapter.systemMonitor.warningColor
    property color sysMonitorCriticalColor: adapter.systemMonitor.criticalColor

    // Dock/Taskbar
    property var pinnedApps: adapter.dock.pinnedApps

    // Web Apps
    property string webAppBrowser: adapter.webApps.browser

    // Color Scheme
    property bool useWallpaperColors: adapter.colorScheme.useWallpaperColors
    property string predefinedScheme: adapter.colorScheme.predefinedScheme
    property bool darkMode: adapter.colorScheme.darkMode

    // ========================================
    // Initialization
    // ========================================
    Component.onCompleted: {
        // Create config directory if it doesn't exist
        Quickshell.execDetached(["mkdir", "-p", configDir]);
        directoriesCreated = true;
        // Set the path to trigger file loading
        settingsFileView.path = settingsFile;
    }

    // ========================================
    // Debounced Save Timer
    // ========================================
    Timer {
        id: saveTimer
        running: false
        interval: 300
        onTriggered: root.saveImmediate()
    }

    function scheduleSave() {
        saveTimer.restart();
    }

    function saveImmediate() {
        settingsFileView.writeAdapter();
        root.settingsSaved();
    }

    // ========================================
    // FileView for Settings Persistence
    // ========================================
    FileView {
        id: settingsFileView
        path: ""
        printErrors: false
        watchChanges: true
        adapter: adapter

        onFileChanged: reload()
        onAdapterUpdated: root.scheduleSave()

        onPathChanged: {
            if (path !== "" && path !== undefined) {
                reload();
            }
        }

        onLoaded: {
            if (!root.isLoaded) {
                console.log("[SettingsService] Settings loaded from:", root.settingsFile);
                root.isLoaded = true;
                root.settingsLoaded();
            }
        }

        onLoadFailed: function (error) {
            if (error.toString().includes("No such file") || error === 2) {
                console.log("[SettingsService] No settings file, creating defaults");
                writeAdapter();
                root.isLoaded = true;
                root.settingsLoaded();
            }
        }
    }

    // ========================================
    // JsonAdapter - Settings Data Structure
    // ========================================
    JsonAdapter {
        id: adapter

        property JsonObject user: JsonObject {
            property string userName: ""
            property string userIcon: "person"
            property string userIconType: "icon"
        }

        property JsonObject bar: JsonObject {
            property string barStyle: "full"
            property string workspaceStyle: "horizontal"
            property string workspaceLabelStyle: "numbers"
            property string systemMonitorStyle: "rings"
            property string dashboardIcon: "dashboard"
            property string barPosition: "top"
            property int barHeight: 36
            property bool barFloating: false
            property int barMargin: 8
            property real barOpacity: 1.0
            property bool barShowBorder: true
            // Widget/Capsule background settings (for islands effect)
            property bool showWidgetBackground: true
            property real widgetBackgroundOpacity: 1.0
        }

        property JsonObject widgets: JsonObject {
            property list<string> left: ["dashboard", "systemMonitor", "music", "activeWindow"]
            property list<string> center: ["workspaces"]
            property list<string> right: ["screenRecorder", "wifi", "volume", "notification", "clock", "battery"]
        }

        property JsonObject appearance: JsonObject {
            property string theme: "dark"
            property string accentColor: "#82D8FF"
            property int cornerRadius: 28
            property bool enableAnimations: true
            property bool enableBlur: true
            property string fontFamily: "Google Sans"
            property string iconFont: "Material Symbols Outlined"
            property bool use24HourFormat: false
        }

        property JsonObject colorScheme: JsonObject {
            property bool useWallpaperColors: false
            property string predefinedScheme: "Zenith"
            property bool darkMode: true
        }

        property JsonObject screen: JsonObject {
            property bool timeoutEnabled: true
            property int timeoutMinutes: 5
            property bool lockOnTimeout: true
            property bool lockOnSuspend: true
        }

        property JsonObject notifications: JsonObject {
            property bool doNotDisturb: false
            property bool showPreviews: true
            property int notificationTimeout: 5000
        }

        property JsonObject wallpaper: JsonObject {
            property string wallpaperPath: ""
            property bool overviewEnabled: false
        }

        property JsonObject location: JsonObject {
            property string name: "Paris, France"
            property bool weatherEnabled: true
        }

        property JsonObject nightLight: JsonObject {
            property bool enabled: false
            property int nightTemp: 4500
            property int dayTemp: 6500
            property bool autoSchedule: true
            property string manualSunrise: "06:00"
            property string manualSunset: "22:00"
            property bool forced: false
        }

        property JsonObject systemMonitor: JsonObject {
            property bool useColors: false
            property string normalColor: "#4ade80"
            property string warningColor: "#fbbf24"
            property string criticalColor: "#f87171"
        }

        // Pinned apps for taskbar/dock
        property JsonObject dock: JsonObject {
            property list<string> pinnedApps: []
        }

        // Web Apps settings
        property JsonObject webApps: JsonObject {
            property string browser: "chromium"
        }
    }

    // Helper function to get widget metadata by id
    function getWidgetInfo(widgetId: string): var {
        for (var i = 0; i < availableWidgets.length; i++) {
            if (availableWidgets[i].id === widgetId) {
                return availableWidgets[i];
            }
        }
        return null;
    }

    // Check if a widget is enabled (in any section)
    function isWidgetEnabled(widgetId: string): bool {
        return leftWidgets.indexOf(widgetId) !== -1 || centerWidgets.indexOf(widgetId) !== -1 || rightWidgets.indexOf(widgetId) !== -1;
    }

    // Get which section a widget is in
    function getWidgetSection(widgetId: string): string {
        if (leftWidgets.indexOf(widgetId) !== -1)
            return "left";
        if (centerWidgets.indexOf(widgetId) !== -1)
            return "center";
        if (rightWidgets.indexOf(widgetId) !== -1)
            return "right";
        return "";
    }

    // ========================================
    // Setter Functions
    // ========================================

    // User
    function setUserName(name) {
        adapter.user.userName = name;
    }
    function setUserIcon(icon) {
        adapter.user.userIcon = icon;
    }
    function setUserIconType(type) {
        adapter.user.userIconType = type;
    }

    // Bar
    function setBarStyle(style) {
        adapter.bar.barStyle = style;
    }
    function setWorkspaceStyle(style) {
        adapter.bar.workspaceStyle = style;
    }
    function setWorkspaceLabelStyle(style) {
        adapter.bar.workspaceLabelStyle = style;
    }
    function setSystemMonitorStyle(style) {
        adapter.bar.systemMonitorStyle = style;
    }
    function setDashboardIcon(icon) {
        adapter.bar.dashboardIcon = icon;
    }
    function setBarPosition(position) {
        adapter.bar.barPosition = position;
    }
    function setBarHeight(height) {
        adapter.bar.barHeight = height;
    }
    function setBarFloating(floating) {
        adapter.bar.barFloating = floating;
    }
    function setBarMargin(margin) {
        adapter.bar.barMargin = margin;
    }
    function setBarOpacity(opacity) {
        adapter.bar.barOpacity = opacity;
    }
    function setBarShowBorder(show) {
        adapter.bar.barShowBorder = show;
    }
    function setBarEditMode(editMode) {
        barEditMode = editMode;
    }
    function setShowWidgetBackground(show) {
        adapter.bar.showWidgetBackground = show;
    }
    function setWidgetBackgroundOpacity(opacity) {
        adapter.bar.widgetBackgroundOpacity = opacity;
    }

    // Widgets
    function setLeftWidgets(widgets) {
        adapter.widgets.left = widgets;
    }
    function setCenterWidgets(widgets) {
        adapter.widgets.center = widgets;
    }
    function setRightWidgets(widgets) {
        adapter.widgets.right = widgets;
    }

    // Appearance
    function setTheme(value) {
        adapter.appearance.theme = value;
    }
    function setAccentColor(color) {
        adapter.appearance.accentColor = color;
    }
    function setCornerRadius(radius) {
        adapter.appearance.cornerRadius = radius;
    }
    function setEnableAnimations(value) {
        adapter.appearance.enableAnimations = value;
    }
    function setEnableBlur(value) {
        adapter.appearance.enableBlur = value;
    }
    function setFontFamily(font) {
        adapter.appearance.fontFamily = font;
    }
    function setIconFont(font) {
        adapter.appearance.iconFont = font;
    }
    function setUse24HourFormat(value) {
        adapter.appearance.use24HourFormat = value;
    }

    // Screen
    function setScreenTimeoutEnabled(value) {
        adapter.screen.timeoutEnabled = value;
    }
    function setScreenTimeoutMinutes(minutes) {
        adapter.screen.timeoutMinutes = minutes;
    }
    function setLockOnTimeout(value) {
        adapter.screen.lockOnTimeout = value;
    }
    function setLockOnSuspend(value) {
        adapter.screen.lockOnSuspend = value;
    }

    // Notifications
    function setDoNotDisturb(value) {
        adapter.notifications.doNotDisturb = value;
    }
    function setShowPreviews(value) {
        adapter.notifications.showPreviews = value;
    }
    function setNotificationTimeout(timeout) {
        adapter.notifications.notificationTimeout = timeout;
    }

    // Wallpaper
    function setWallpaperPath(path) {
        adapter.wallpaper.wallpaperPath = path;
    }
    function setWallpaperOverviewEnabled(enabled) {
        adapter.wallpaper.overviewEnabled = enabled;
    }

    // Location
    function setLocationName(name) {
        adapter.location.name = name;
    }
    function setWeatherEnabled(enabled) {
        adapter.location.weatherEnabled = enabled;
    }

    // Night Light
    function setNightLightEnabled(enabled) {
        adapter.nightLight.enabled = enabled;
    }
    function setNightLightTemp(temp) {
        adapter.nightLight.nightTemp = temp;
    }

    // System Monitor
    function setSysMonitorUseColors(value) {
        adapter.systemMonitor.useColors = value;
    }
    function setSysMonitorNormalColor(color) {
        adapter.systemMonitor.normalColor = color;
    }
    function setSysMonitorWarningColor(color) {
        adapter.systemMonitor.warningColor = color;
    }
    function setSysMonitorCriticalColor(color) {
        adapter.systemMonitor.criticalColor = color;
    }

    // Dock/Taskbar
    function setPinnedApps(apps) {
        adapter.dock.pinnedApps = apps;
    }

    // Web Apps
    function setWebAppBrowser(browser) {
        adapter.webApps.browser = browser;
    }

    // Color Scheme
    function setUseWallpaperColors(value) {
        adapter.colorScheme.useWallpaperColors = value;
    }
    function setPredefinedScheme(scheme) {
        adapter.colorScheme.predefinedScheme = scheme;
    }
    function setDarkMode(value) {
        adapter.colorScheme.darkMode = value;
    }

    // Legacy compatibility
    function setIsPill(value) {
        setBarStyle(value ? "pill" : "full");
    }

    // ========================================
    // Widget Helper Functions
    // ========================================
    function addWidget(widgetId, section) {
        removeWidget(widgetId);
        var list;
        switch (section) {
        case "left":
            list = leftWidgets.slice();
            list.push(widgetId);
            setLeftWidgets(list);
            break;
        case "center":
            list = centerWidgets.slice();
            list.push(widgetId);
            setCenterWidgets(list);
            break;
        case "right":
            list = rightWidgets.slice();
            list.push(widgetId);
            setRightWidgets(list);
            break;
        }
    }

    function removeWidget(widgetId) {
        var idx;
        idx = leftWidgets.indexOf(widgetId);
        if (idx !== -1) {
            var l = leftWidgets.slice();
            l.splice(idx, 1);
            setLeftWidgets(l);
        }
        idx = centerWidgets.indexOf(widgetId);
        if (idx !== -1) {
            var c = centerWidgets.slice();
            c.splice(idx, 1);
            setCenterWidgets(c);
        }
        idx = rightWidgets.indexOf(widgetId);
        if (idx !== -1) {
            var r = rightWidgets.slice();
            r.splice(idx, 1);
            setRightWidgets(r);
        }
    }

    function moveWidget(widgetId, section, newIndex) {
        var list;
        switch (section) {
        case "left":
            list = leftWidgets.slice();
            break;
        case "center":
            list = centerWidgets.slice();
            break;
        case "right":
            list = rightWidgets.slice();
            break;
        default:
            return;
        }
        var oldIndex = list.indexOf(widgetId);
        if (oldIndex === -1)
            return;
        list.splice(oldIndex, 1);
        list.splice(newIndex, 0, widgetId);
        switch (section) {
        case "left":
            setLeftWidgets(list);
            break;
        case "center":
            setCenterWidgets(list);
            break;
        case "right":
            setRightWidgets(list);
            break;
        }
    }

    function moveWidgetUp(widgetId) {
        var section = getWidgetSection(widgetId);
        if (!section)
            return;
        var list = section === "left" ? leftWidgets : section === "center" ? centerWidgets : rightWidgets;
        var idx = list.indexOf(widgetId);
        if (idx > 0)
            moveWidget(widgetId, section, idx - 1);
    }

    function moveWidgetDown(widgetId) {
        var section = getWidgetSection(widgetId);
        if (!section)
            return;
        var list = section === "left" ? leftWidgets : section === "center" ? centerWidgets : rightWidgets;
        var idx = list.indexOf(widgetId);
        if (idx < list.length - 1)
            moveWidget(widgetId, section, idx + 1);
    }

    function resetWidgetsToDefault() {
        setLeftWidgets(["dashboard", "systemMonitor", "music", "activeWindow"]);
        setCenterWidgets(["workspaces"]);
        setRightWidgets(["screenRecorder", "wifi", "volume", "notification", "clock", "battery"]);
    }
}
