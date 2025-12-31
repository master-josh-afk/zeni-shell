pragma Singleton
import QtQuick

QtObject {
    id: registry

    // Widget registry - maps widget IDs to their metadata
    readonly property var widgets: ({
            "workspaces": {
                id: "workspaces",
                name: "Workspaces",
                icon: "space_dashboard",
                description: "Workspace indicator and switcher",
                category: "system",
                defaultSection: "left",
                allowUserSettings: true,
                // Custom settings for this widget
                style: "vertical"  // vertical, horizontal, dots, pills
            },
            "systemMonitor": {
                id: "systemMonitor",
                name: "System Monitor",
                icon: "monitoring",
                description: "CPU, RAM, and system stats",
                category: "system",
                defaultSection: "left",
                allowUserSettings: true,
                style: "rings"  // rings, bars, minimal, detailed, graph, pill
            },
            "music": {
                id: "music",
                name: "Media Player",
                icon: "music_note",
                description: "Now playing controls",
                category: "media",
                defaultSection: "left",
                allowUserSettings: false
            },
            "activeWindow": {
                id: "activeWindow",
                name: "Active Window",
                icon: "web_asset",
                description: "Current window title",
                category: "info",
                defaultSection: "left",
                allowUserSettings: false
            },
            "clock": {
                id: "clock",
                name: "Clock",
                icon: "schedule",
                description: "Time and date display",
                category: "info",
                defaultSection: "center",
                allowUserSettings: true,
                use24Hour: false,
                showDate: true
            },
            "centerDisplay": {
                id: "centerDisplay",
                name: "Center Display",
                icon: "view_agenda",
                description: "Clock with active window",
                category: "layout",
                defaultSection: "center",
                allowUserSettings: true,
                use24Hour: false,
                showActiveWindow: true
            },
            "wifi": {
                id: "wifi",
                name: "WiFi",
                icon: "wifi",
                description: "Network status and controls",
                category: "network",
                defaultSection: "right",
                allowUserSettings: false
            },
            "bluetooth": {
                id: "bluetooth",
                name: "Bluetooth",
                icon: "bluetooth",
                description: "Bluetooth devices and controls",
                category: "network",
                defaultSection: "right",
                allowUserSettings: false
            },
            "volume": {
                id: "volume",
                name: "Volume",
                icon: "volume_up",
                description: "Audio controls",
                category: "media",
                defaultSection: "right",
                allowUserSettings: false
            },
            "battery": {
                id: "battery",
                name: "Battery",
                icon: "battery_full",
                description: "Battery status",
                category: "power",
                defaultSection: "right",
                allowUserSettings: false
            },
            "dashboard": {
                id: "dashboard",
                name: "Dashboard",
                icon: "dashboard",
                description: "Quick settings panel",
                category: "modules",
                defaultSection: "right",
                allowUserSettings: true,
                iconName: "dashboard"
            },
            "notification": {
                id: "notification",
                name: "Notifications",
                icon: "notifications",
                description: "Notification center",
                category: "modules",
                defaultSection: "right",
                allowUserSettings: false
            },
            "clipboard": {
                id: "clipboard",
                name: "Clipboard",
                icon: "content_paste",
                description: "Clipboard history",
                category: "modules",
                defaultSection: "right",
                allowUserSettings: false
            },
            "systemTray": {
                id: "systemTray",
                name: "System Tray",
                icon: "dock",
                description: "Background apps and system tray items",
                category: "system",
                defaultSection: "left",
                allowUserSettings: false
            },
            "screenRecorder": {
                id: "screenRecorder",
                name: "Screen Recorder",
                icon: "screen_record",
                description: "Screen recording controls",
                category: "modules",
                defaultSection: "right",
                allowUserSettings: false
            },
            "spacer": {
                id: "spacer",
                name: "Spacer",
                icon: "space_bar",
                description: "Flexible space between widgets",
                category: "layout",
                defaultSection: "left",
                allowUserSettings: true,
                width: 16  // default width in pixels
            }
        })

    // Categories for grouping in the widget library
    readonly property var categories: [
        {
            id: "system",
            name: "System",
            icon: "computer"
        },
        {
            id: "media",
            name: "Media",
            icon: "headphones"
        },
        {
            id: "info",
            name: "Information",
            icon: "info"
        },
        {
            id: "network",
            name: "Network",
            icon: "language"
        },
        {
            id: "power",
            name: "Power",
            icon: "battery_full"
        },
        {
            id: "modules",
            name: "Modules",
            icon: "widgets"
        },
        {
            id: "layout",
            name: "Layout",
            icon: "view_column"
        }
    ]

    // Check if a widget exists in the registry
    function hasWidget(widgetId) {
        return widgets.hasOwnProperty(widgetId);
    }

    // Get widget metadata by ID
    function getWidget(widgetId) {
        return widgets[widgetId] || null;
    }

    // Get all widget IDs
    function getAllWidgetIds() {
        return Object.keys(widgets);
    }

    // Get widgets by category
    function getWidgetsByCategory(category) {
        var result = [];
        for (var id in widgets) {
            if (widgets[id].category === category) {
                result.push(widgets[id]);
            }
        }
        return result;
    }

    // Get all widgets as an array (for listing)
    function getAllWidgets() {
        var result = [];
        for (var id in widgets) {
            result.push(widgets[id]);
        }
        return result;
    }

    // Get widget icon
    function getWidgetIcon(widgetId) {
        var widget = widgets[widgetId];
        return widget ? widget.icon : "help";
    }

    // Get widget name
    function getWidgetName(widgetId) {
        var widget = widgets[widgetId];
        return widget ? widget.name : widgetId;
    }

    // Get default settings for a widget
    function getDefaultSettings(widgetId) {
        var widget = widgets[widgetId];
        if (!widget)
            return {};

        var settings = {};
        for (var key in widget) {
            if (key !== "id" && key !== "name" && key !== "icon" && key !== "description" && key !== "category" && key !== "defaultSection" && key !== "allowUserSettings") {
                settings[key] = widget[key];
            }
        }
        return settings;
    }
}
