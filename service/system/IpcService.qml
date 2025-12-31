pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."
import ".." as Service
import "../../components/theme"

QtObject {
    id: ipcService

    // ========================================
    // Signals for UI components to connect to
    // ========================================

    // Popup signals
    signal openWallpaperPicker
    signal openSettings(int section)
    signal closeSettings
    signal toggleSettings
    signal openVolumePopup
    signal openWifiPopup
    signal openBluetoothPopup
    signal openBatteryPopup
    signal openPowerMenu
    signal openDashboard
    signal openCalendar
    signal openSystemMonitor
    signal openAppLauncher
    signal openLockscreen
    signal openWallpaperDrawer
    signal openWallpaperOverlay
    signal openDevTools
    signal openNotificationCenter
    signal openClipboard
    signal openComponentsTest
    signal openWelcome
    signal openScreenRecorder
    signal openWebAppCreator
    signal openSchemeDownloader
    signal openUpdatePopup
    signal closeAllPopups

    // OSD signals
    signal showVolumeOsd
    signal showBrightnessOsd

    // Action signals
    signal reloadShell

    // ========================================
    // IPC Handler - registered as "shell"
    // ========================================

    property IpcHandler handler: IpcHandler {
        target: "shell"

        // ========================================
        // Wallpaper Functions
        // ========================================

        function wallpaper(): void {
            ipcService.openWallpaperOverlay();
        }

        function wallpaperOverlay(): void {
            ipcService.openWallpaperOverlay();
        }

        function setWallpaper(path: string): void {
            WallpaperService.setWallpaper(path);
        }

        function getWallpaper(): string {
            return WallpaperService.wallpaperPath;
        }

        function clearWallpaper(): void {
            WallpaperService.clearWallpaper();
        }

        // ========================================
        // Settings Functions
        // ========================================

        function settings(): void {
            ipcService.openSettings(-1);
        }

        function settingsSection(section: int): void {
            ipcService.openSettings(section);
        }

        function closeSettingsWindow(): void {
            ipcService.closeSettings();
        }

        function toggleSettingsWindow(): void {
            ipcService.toggleSettings();
        }

        // ========================================
        // Popup Functions
        // ========================================

        function volume(): void {
            ipcService.openVolumePopup();
        }

        function wifi(): void {
            ipcService.openWifiPopup();
        }

        function bluetooth(): void {
            ipcService.openBluetoothPopup();
        }

        function battery(): void {
            ipcService.openBatteryPopup();
        }

        function power(): void {
            ipcService.openPowerMenu();
        }

        function dashboard(): void {
            ipcService.openDashboard();
        }

        function calendar(): void {
            ipcService.openCalendar();
        }

        function sysmon(): void {
            ipcService.openSystemMonitor();
        }

        function sysmonStyle(style: string): string {
            var validStyles = ["rings", "bars", "minimal", "detailed", "graph", "pill"];
            if (validStyles.indexOf(style) !== -1) {
                SettingsService.setSystemMonitorStyle(style);
                return "System monitor style set to: " + style;
            } else {
                return "Invalid style. Available: " + validStyles.join(", ");
            }
        }

        function getSysmonStyle(): string {
            return SettingsService.systemMonitorStyle || "rings";
        }

        function setDashboardIcon(icon: string): void {
            SettingsService.setDashboardIcon(icon);
        }

        function getDashboardIcon(): string {
            return SettingsService.dashboardIcon;
        }

        function launcher(): void {
            ipcService.openAppLauncher();
        }

        function lock(): void {
            ipcService.openLockscreen();
        }

        function wallpapers(): void {
            ipcService.openWallpaperDrawer();
        }

        function clipboard(): void {
            ipcService.openClipboard();
        }

        function devtools(): void {
            ipcService.openDevTools();
        }

        function notifications(): void {
            ipcService.openNotificationCenter();
        }

        function componentsTest(): void {
            ipcService.openComponentsTest();
        }

        function uitest(): void {
            ipcService.openComponentsTest();
        }

        function closePopups(): void {
            ipcService.closeAllPopups();
        }

        function welcome(): void {
            ipcService.openWelcome();
        }

        function recorder(): void {
            ipcService.openScreenRecorder();
        }

        function screenrecorder(): void {
            ipcService.openScreenRecorder();
        }

        function webapp(): void {
            ipcService.openWebAppCreator();
        }

        function createwebapp(): void {
            ipcService.openWebAppCreator();
        }

        // ========================================
        // Volume Control Functions
        // ========================================

        function setVolume(level: int): void {
            VolumeService.setVolume(level);
            ipcService.showVolumeOsd();
        }

        function getVolume(): int {
            return VolumeService.volume;
        }

        function mute(): void {
            VolumeService.toggleMute();
            ipcService.showVolumeOsd();
        }

        function isMuted(): bool {
            return VolumeService.muted;
        }

        function volumeUp(amount: int): void {
            var step = amount > 0 ? amount : 5;
            VolumeService.setVolume(Math.min(100, VolumeService.volume + step));
            ipcService.showVolumeOsd();
        }

        function volumeDown(amount: int): void {
            var step = amount > 0 ? amount : 5;
            VolumeService.setVolume(Math.max(0, VolumeService.volume - step));
            ipcService.showVolumeOsd();
        }

        // ========================================
        // Brightness Control Functions
        // ========================================

        function setBrightness(level: int): void {
            BrightnessService.setBrightness(level);
            ipcService.showBrightnessOsd();
        }

        function getBrightness(): int {
            return BrightnessService.brightness;
        }

        function brightnessUp(amount: int): void {
            var step = amount > 0 ? amount : 5;
            BrightnessService.increase(step);
            ipcService.showBrightnessOsd();
        }

        function brightnessDown(amount: int): void {
            var step = amount > 0 ? amount : 5;
            BrightnessService.decrease(step);
            ipcService.showBrightnessOsd();
        }

        // ========================================
        // OSD Functions
        // ========================================

        function osdVolume(): void {
            ipcService.showVolumeOsd();
        }

        function osdBrightness(): void {
            ipcService.showBrightnessOsd();
        }

        // ========================================
        // Theme Functions
        // ========================================

        function theme(name: string): void {
            M3Theme.setTheme(name);
        }

        function getTheme(): string {
            return M3Theme.currentTheme;
        }

        function nextTheme(): void {
            M3Theme.nextTheme();
        }

        function listThemes(): string {
            return "Available themes: ocean, mint, sunset, lavender, rose, dynamic\nCurrent: " + M3Theme.currentTheme + (M3Theme.isDynamic ? " (extracting colors from wallpaper)" : "");
        }

        function dynamicTheme(): void {
            M3Theme.setTheme("dynamic");
        }

        function refreshColors(): void {
            M3Theme.refreshDynamicColors();
        }

        // ========================================
        // Notification Test Functions
        // ========================================

        function testNotification(type: string): string {
            var validTypes = ["normal", "critical", "actions", "long", "low"];
            var t = type || "normal";
            if (validTypes.indexOf(t) === -1) {
                return "Invalid type. Available: " + validTypes.join(", ");
            }
            Service.NotificationService.sendTestNotification(t);
            return "Sent " + t + " test notification";
        }

        function testNotificationBurst(count: int): string {
            var c = count > 0 ? count : 3;
            Service.NotificationService.sendTestNotificationBurst(c);
            return "Sent " + c + " test notifications";
        }

        // ========================================
        // Utility Functions
        // ========================================

        function ping(): string {
            return "pong";
        }

        function reload(): void {
            ipcService.reloadShell();
        }

        // ========================================
        // Update Functions
        // ========================================

        function checkUpdates(): string {
            Service.GitHubService.refresh();
            return "Checking for updates...";
        }

        function version(): string {
            return "Current: " + Service.UpdateService.currentVersion + 
                   "\nLatest: " + (Service.GitHubService.latestVersion || "unknown");
        }

        function updateAvailable(): bool {
            return Service.UpdateService.updateAvailable;
        }

        function openRelease(): void {
            Service.UpdateService.openReleasePage();
        }

        function updates(): void {
            ipcService.openUpdatePopup();
        }

        function help(): string {
            return "Available commands:\n" + "  wallpaper           - Open wallpaper overlay (bottom panel)\n" + "  wallpaperOverlay    - Open wallpaper overlay (bottom panel)\n" + "  wallpapers          - Open wallpaper drawer (side panel)\n" + "  setWallpaper PATH   - Set wallpaper to path\n" + "  getWallpaper        - Get current wallpaper path\n" + "  clearWallpaper      - Clear wallpaper\n" + "  settings            - Open settings window\n" + "  settingsSection N   - Open settings at section N (0-7)\n" + "  closeSettingsWindow - Close settings\n" + "  toggleSettingsWindow - Toggle settings\n" + "  volume              - Open volume popup\n" + "  wifi                - Open wifi popup\n" + "  bluetooth           - Open bluetooth popup\n" + "  battery             - Open battery popup\n" + "  power               - Open power menu\n" + "  calendar            - Open calendar\n" + "  sysmon              - Open system monitor\n" + "  sysmonStyle STYLE   - Set sysmon style (rings/bars/minimal/detailed/graph/pill)\n" + "  getSysmonStyle      - Get current sysmon style\n" + "  launcher            - Open app launcher\n" + "  lock                - Lock the screen\n" + "  devtools            - Open developer tools popup\n" + "  notifications       - Open notification center\n" + "  uitest              - Open UI components test popup\n" + "  componentsTest      - Open UI components test popup\n" + "  closePopups         - Close all popups\n" + "  setVolume N         - Set volume (0-100)\n" + "  getVolume           - Get current volume\n" + "  volumeUp [N]        - Increase volume by N (default 5)\n" + "  volumeDown [N]      - Decrease volume by N (default 5)\n" + "  mute                - Toggle mute\n" + "  isMuted             - Check if muted\n" + "  setBrightness N     - Set brightness (0-100)\n" + "  getBrightness       - Get current brightness\n" + "  brightnessUp [N]    - Increase brightness by N (default 5)\n" + "  brightnessDown [N]  - Decrease brightness by N (default 5)\n" + "  checkUpdates        - Check for shell updates from GitHub\n" + "  version             - Show current and latest version\n" + "  updateAvailable     - Check if an update is available\n" + "  openRelease         - Open the latest release page in browser\n" + "  osdVolume           - Show volume OSD\n" + "  osdBrightness       - Show brightness OSD\n" + "  theme NAME          - Set theme (ocean/mint/sunset/lavender/rose/dynamic)\n" + "  getTheme            - Get current theme name\n" + "  nextTheme           - Cycle to next theme\n" + "  listThemes          - List available themes\n" + "  dynamicTheme        - Enable dynamic colors from wallpaper\n" + "  refreshColors       - Refresh dynamic colors from wallpaper\n" + "  testNotification [TYPE] - Send test notification (normal/critical/actions/long/low)\n" + "  testNotificationBurst [N] - Send N test notifications (default 3)\n" + "  ping                - Returns 'pong'\n" + "  help                - Show this help";
        }
    }
}
