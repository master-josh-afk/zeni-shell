pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray

// Background Apps Service - Shows System Tray items (actual background apps)
Singleton {
    id: root

    // ========================================
    // Properties
    // ========================================

    // List of system tray items (background apps)
    property var trayItems: []

    // Count of tray items
    property int itemCount: trayItems.length

    // Is the service currently refreshing
    property bool isRefreshing: false

    // Hide passive/inactive items
    property bool hidePassive: true

    // Signals for events
    signal trayItemsUpdated
    signal itemActivated(string itemId)

    // ========================================
    // Initialization
    // ========================================
    Component.onCompleted: {
        console.log("[BackgroundAppsService] Service started - using SystemTray");
        updateTrayItems();
    }

    // ========================================
    // SystemTray Connections
    // ========================================
    Connections {
        target: SystemTray.items
        function onValuesChanged() {
            root.updateTrayItems();
        }
    }

    // ========================================
    // Update Tray Items
    // ========================================
    function updateTrayItems() {
        if (!SystemTray.items || !SystemTray.items.values) {
            trayItems = [];
            trayItemsUpdated();
            return;
        }

        isRefreshing = true;

        var items = SystemTray.items.values;
        var result = [];

        for (var i = 0; i < items.length; i++) {
            var item = items[i];
            if (!item)
                continue;

            // Skip passive items if hidePassive is enabled
            if (hidePassive && item.status !== undefined) {
                // SystemTray.Passive = 0, SystemTray.Active = 1, SystemTray.NeedsAttention = 2
                if (item.status === 0) {
                    continue;
                }
            }

            var appData = {
                id: item.id || String(i),
                name: item.tooltipTitle || item.title || item.id || "Unknown",
                icon: item.icon || "",
                status: item.status,
                category: item.category || "",
                tooltipTitle: item.tooltipTitle || "",
                tooltipDescription: item.tooltipDescription || "",
                // Reference to the actual tray item for actions
                trayItem: item,
                // Status helpers
                isActive: item.status === 1,
                needsAttention: item.status === 2
            };

            result.push(appData);
        }

        root.trayItems = result;
        root.trayItemsUpdated();
        root.isRefreshing = false;

        console.log("[BackgroundAppsService] Updated tray items:", result.length);
    }

    // ========================================
    // Refresh function (manual trigger)
    // ========================================
    function refresh() {
        updateTrayItems();
    }

    // ========================================
    // Item Actions
    // ========================================
    function activateItem(item) {
        if (!item || !item.trayItem)
            return;

        if (typeof item.trayItem.activate === "function") {
            item.trayItem.activate();
            itemActivated(item.id);
            console.log("[BackgroundAppsService] Activated:", item.name);
        }
    }

    function secondaryActivate(item) {
        if (!item || !item.trayItem)
            return;

        if (typeof item.trayItem.secondaryActivate === "function") {
            item.trayItem.secondaryActivate();
        }
    }

    function scroll(item, delta, horizontal) {
        if (!item || !item.trayItem)
            return;

        if (typeof item.trayItem.scroll === "function") {
            item.trayItem.scroll(delta, horizontal);
        }
    }

    // ========================================
    // Helper Functions
    // ========================================
    function getItemById(id) {
        return trayItems.find(item => item.id === id);
    }

    function getItemByName(name) {
        var lowerName = name.toLowerCase();
        return trayItems.find(item => (item.name && item.name.toLowerCase().indexOf(lowerName) !== -1));
    }

    // Get initials from app name for fallback icon
    function getAppInitials(name) {
        if (!name || name.length === 0)
            return "??";

        // Clean up the name
        var cleanName = name.replace(/[^a-zA-Z0-9\s]/g, "").trim();
        if (cleanName.length === 0)
            return name.substring(0, 2).toUpperCase();

        var words = cleanName.split(/\s+/);
        if (words.length >= 2) {
            // First letter of first two words
            return (words[0].charAt(0) + words[1].charAt(0)).toUpperCase();
        } else if (cleanName.length >= 2) {
            // First two letters
            return cleanName.substring(0, 2).toUpperCase();
        } else {
            return cleanName.toUpperCase();
        }
    }

    // Generate a color from app name for fallback icon
    function getAppColor(name) {
        if (!name)
            return "#6366f1"; // Default indigo

        // Simple hash function
        var hash = 0;
        for (var i = 0; i < name.length; i++) {
            hash = name.charCodeAt(i) + ((hash << 5) - hash);
        }

        // Generate hue from hash (0-360)
        var hue = Math.abs(hash % 360);
        // Return HSL color with good saturation and lightness
        return Qt.hsla(hue / 360, 0.65, 0.45, 1.0);
    }

    // Check if item has a usable icon
    function hasIcon(item) {
        if (!item || !item.trayItem)
            return false;

        // Check if the tray item has an icon property that's valid
        return item.trayItem.icon !== undefined && item.trayItem.icon !== null;
    }
}
