import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import "./components" as Components
import "./components/popups" as Popups
import "./service" as Service

ShellRoot {
    id: root

    // ========================================
    // Wallpaper Background (one per screen, renders behind everything)
    // ========================================
    Components.WallpaperBackground {}

    // ========================================
    // Initialize IPC Service (enables `qs ipc call shell <command>`)
    // ========================================
    property var ipcService: Service.IpcService
    property var notificationService: Service.NotificationService
    property var batteryNotifier: Service.BatteryNotifier
    property var nightLightService: Service.NightLightService
    property var idleService: Service.IdleService
    property var colorSchemeService: Service.ColorSchemeService
    property var gitHubService: Service.GitHubService
    property var updateService: Service.UpdateService

    // Initialize ColorSchemeService after settings are loaded
    Connections {
        target: Service.SettingsService
        function onSettingsLoaded() {
            Service.ColorSchemeService.init();
            // Initialize update services after settings
            Service.GitHubService.init();
            Service.UpdateService.init();
        }
    }

    // Connect GitHubService to UpdateService
    Connections {
        target: Service.GitHubService
        function onDataUpdated() {
            Service.UpdateService.checkForUpdates(
                Service.GitHubService.latestVersion,
                Service.GitHubService.latestVersionUrl,
                Service.GitHubService.releaseNotes
            );
        }
    }

    // Handle update notifications
    Connections {
        target: Service.UpdateService
        function onUpdateFound(fromVersion, toVersion) {
            console.log("[Shell] Update available:", fromVersion, "->", toVersion);
            // Show the update popup
            updatePopup.open();
        }
        function onChangelogReady(version, notes) {
            console.log("[Shell] Changelog ready for version:", version);
        }
    }

    // Bind IdleService to SettingsService
    Binding {
        target: Service.IdleService
        property: "enabled"
        value: Service.SettingsService.screenTimeoutEnabled
    }
    Binding {
        target: Service.IdleService
        property: "timeoutSeconds"
        value: Service.SettingsService.screenTimeoutMinutes * 60
    }
    Binding {
        target: Service.IdleService
        property: "lockOnTimeout"
        value: Service.SettingsService.lockOnTimeout
    }
    Binding {
        target: Service.IdleService
        property: "lockOnSuspend"
        value: Service.SettingsService.lockOnSuspend
    }

    // Connect IdleService lock signal to lockscreen
    Connections {
        target: Service.IdleService
        function onLockRequested() {
            lockscreenManager.lock();
        }
    }

    // ========================================
    // Bar for each screen (Unified customizable bar)
    // ========================================
    Variants {
        model: Quickshell.screens

        Components.UnifiedBar {}
    }

    // ========================================
    // Settings Window (single instance on primary screen)
    // ========================================
    Components.SettingsWindow {
        id: settingsWindow
        screen: Quickshell.screens[0]
    }

    // ========================================
    // OSD for Volume and Brightness (one per screen)
    // ========================================
    Variants {
        model: Quickshell.screens

        Popups.OSD {
            required property ShellScreen modelData
            screen: modelData
        }
    }

    // ========================================
    // Notifications (one per screen)
    // ========================================
    Variants {
        model: Quickshell.screens

        Popups.NotificationPopup {
            required property ShellScreen modelData
            screen: modelData
        }
    }

    // ========================================
    // App Launcher (opens on current screen)
    // ========================================
    Popups.AppLauncher {
        id: appLauncher
        screen: Service.ScreenDetectorService.currentScreen
    }

    // ========================================
    // Wallpaper Drawer (side-sliding panel)
    // ========================================
    Popups.WallpaperDrawer {
        id: wallpaperDrawer
        screen: Service.ScreenDetectorService.currentScreen
    }

    // ========================================
    // Developer Tools Popup (center screen)
    // ========================================
    Popups.DevToolsPopup {
        id: devToolsPopup
        screen: Service.ScreenDetectorService.currentScreen
    }

    // ========================================
    // Wallpaper Overlay
    // ========================================
    Popups.WallpaperOverlay {
        id: wallpaperOverlay
        screen: Service.ScreenDetectorService.currentScreen
    }

    // ========================================
    // Wallpaper Overview (Niri blurred background)
    // ========================================
    Popups.WallpaperOverview {
        id: wallpaperOverview
    }

    // ========================================
    // UI Components Test Popup
    // ========================================
    Popups.ComponentsTestPopup {
        id: componentsTestPopup
        screen: Service.ScreenDetectorService.currentScreen
    }

    // ========================================
    // Welcome Dialog (First-time setup)
    // ========================================
    Popups.WelcomeDialog {
        id: welcomeDialog
        screen: Service.ScreenDetectorService.currentScreen
    }

    // ========================================
    // Screen Recorder Popup
    // ========================================
    Popups.ScreenRecorderPopup {
        id: screenRecorderPopup
        screen: Service.ScreenDetectorService.currentScreen
    }

    // ========================================
    // Power Menu
    // ========================================
    Popups.PowerMenu {
        id: powerMenu
        screen: Service.ScreenDetectorService.currentScreen
    }

    // ========================================
    // Color Scheme Downloader
    // ========================================
    Popups.SchemeDownloader {
        id: schemeDownloader
        screen: Service.ScreenDetectorService.currentScreen
    }

    Connections {
        target: Service.IpcService
        function onOpenSchemeDownloader() {
            schemeDownloader.open();
        }
    }

    // ========================================
    // Update Popup
    // ========================================
    Popups.UpdatePopup {
        id: updatePopup
        screen: Service.ScreenDetectorService.currentScreen
    }

    // ========================================
    // Web App Creator Dialog
    // ========================================
    Popups.WebAppCreatorDialog {
        id: webAppCreatorDialog
        screen: Service.ScreenDetectorService.currentScreen
        
        onAppCreated: function(name, url, icon) {
            console.log("Web app created:", name, "->", url)
        }
    }

    // ========================================
    // Lockscreen (uses WlSessionLock - proper Wayland session lock)
    // WlSessionLock automatically handles all screens
    // ========================================
    Popups.Lockscreen {
        id: lockscreenInstance
        onUnlockRequested: lockscreenManager.unlock()
    }

    // Lockscreen state manager
    QtObject {
        id: lockscreenManager
        property bool isLocked: false

        function lock() {
            lockscreenInstance.lock();
            isLocked = true;
        }

        function unlock() {
            isLocked = false;
        }
    }

    // ========================================
    // IPC Connections
    // ========================================
    Connections {
        target: Service.IpcService

        Component.onCompleted: {
            console.log("NightLight Service status:", nightLightService ? "Active" : "Inactive");
        }

        function onOpenAppLauncher() {
            Service.ScreenDetectorService.withCurrentScreen(function (screen) {
                appLauncher.screen = screen;
                appLauncher.open();
            });
        }

        function onOpenLockscreen() {
            lockscreenManager.lock();
        }

        function onOpenWallpaperDrawer() {
            Service.ScreenDetectorService.withCurrentScreen(function (screen) {
                wallpaperDrawer.screen = screen;
                wallpaperDrawer.open();
            });
        }

        function onOpenDevTools() {
            Service.ScreenDetectorService.withCurrentScreen(function (screen) {
                devToolsPopup.screen = screen;
                devToolsPopup.open();
            });
        }

        function onOpenWallpaperOverlay() {
            Service.ScreenDetectorService.withCurrentScreen(function (screen) {
                wallpaperOverlay.screen = screen;
                wallpaperOverlay.open();
            });
        }

        function onOpenComponentsTest() {
            Service.ScreenDetectorService.withCurrentScreen(function (screen) {
                componentsTestPopup.screen = screen;
                componentsTestPopup.toggle();
            });
        }

        function onOpenWelcome() {
            Service.ScreenDetectorService.withCurrentScreen(function (screen) {
                welcomeDialog.screen = screen;
                welcomeDialog.open();
            });
        }

        function onOpenScreenRecorder() {
            Service.ScreenDetectorService.withCurrentScreen(function (screen) {
                screenRecorderPopup.screen = screen;
                screenRecorderPopup.toggle();
            });
        }

        function onOpenPowerMenu() {
            Service.ScreenDetectorService.withCurrentScreen(function (screen) {
                powerMenu.screen = screen;
                powerMenu.isOpen = true;
            });
        }

        function onOpenWebAppCreator() {
            Service.ScreenDetectorService.withCurrentScreen(function (screen) {
                webAppCreatorDialog.screen = screen;
                webAppCreatorDialog.open();
            });
        }

        function onOpenUpdatePopup() {
            Service.ScreenDetectorService.withCurrentScreen(function (screen) {
                updatePopup.screen = screen;
                updatePopup.open();
            });
        }

        function onCloseAllPopups() {
            appLauncher.close();
            wallpaperDrawer.close();
            wallpaperOverlay.close();
            devToolsPopup.close();
            componentsTestPopup.close();
            welcomeDialog.close();
            screenRecorderPopup.close();
            powerMenu.isOpen = false;
            webAppCreatorDialog.close();
            updatePopup.close();
        }
    }
}
