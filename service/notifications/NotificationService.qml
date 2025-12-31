pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import ".." as Service

Singleton {
    id: notificationService

    // ========================================
    // Notification Server
    // ========================================
    property NotificationServer server: NotificationServer {
        id: notifServer

        // Advertise capabilities
        bodySupported: true
        actionsSupported: true
        persistenceSupported: true
        bodyHyperlinksSupported: true
        bodyImagesSupported: true
        imageSupported: true

        // Keep notifications on reload
        keepOnReload: true

        onNotification: function (notification) {
            // Check Do Not Disturb setting
            var dnd = Service.SettingsService.doNotDisturb || false;

            // Always add to history
            notificationService.addToHistory(notification);
            notificationService.unreadCount++;

            // Only show popup if DND is off
            if (!dnd) {
                notificationService.notificationReceived(notification);
            }
        }
    }

    // ========================================
    // Signals
    // ========================================
    signal notificationReceived(var notification)
    signal notificationClosed(int id)

    // ========================================
    // Properties
    // ========================================
    property var trackedNotifications: notifServer.trackedNotifications
    property var notificationHistory: []
    property int historyLimit: 50
    property int unreadCount: 0

    // ========================================
    // Functions
    // ========================================

    function addToHistory(notification) {
        var historyItem = {
            id: notification.id,
            appName: notification.desktopEntry || "Unknown",
            appIcon: notification.appIcon || "",
            summary: notification.summary || "",
            body: notification.body || "",
            urgency: notification.urgency,
            time: new Date(),
            image: notification.image || ""
        };

        var newHistory = [historyItem].concat(notificationHistory);
        if (newHistory.length > historyLimit) {
            newHistory = newHistory.slice(0, historyLimit);
        }
        notificationHistory = newHistory;
    }

    function dismissNotification(notification) {
        if (notification && notification.dismiss) {
            notification.dismiss();
            notificationClosed(notification.id);
        }
    }

    function markAllRead() {
        unreadCount = 0;
    }

    function dismissAll() {
        var notifications = trackedNotifications.values;
        for (var i = 0; i < notifications.length; i++) {
            if (notifications[i].dismiss) {
                notifications[i].dismiss();
            }
        }
    }

    function clearHistory() {
        notificationHistory = [];
    }

    function invokeAction(notification, action) {
        if (action && action.invoke) {
            action.invoke();
        }
    }

    function getUrgencyColor(urgency) {
        switch (urgency) {
        case NotificationUrgency.Critical:
            return "#FFB4AB"; // Error color
        case NotificationUrgency.Normal:
            return "#82D8FF"; // Primary color
        case NotificationUrgency.Low:
        default:
            return "#B8C8D4"; // Secondary color
        }
    }

    function getUrgencyIcon(urgency) {
        switch (urgency) {
        case NotificationUrgency.Critical:
            return "error";
        case NotificationUrgency.Normal:
            return "notifications";
        case NotificationUrgency.Low:
        default:
            return "notifications_none";
        }
    }

    // Format time for display
    function formatTime(date) {
        var now = new Date();
        var diff = now - date;
        var seconds = Math.floor(diff / 1000);
        var minutes = Math.floor(seconds / 60);
        var hours = Math.floor(minutes / 60);

        if (seconds < 60) {
            return "Just now";
        } else if (minutes < 60) {
            return minutes + "m ago";
        } else if (hours < 24) {
            return hours + "h ago";
        } else {
            return date.toLocaleDateString();
        }
    }

    // ========================================
    // Test Notification Functions
    // ========================================

    // Send a test notification using notify-send
    function sendTestNotification(type) {
        var cmd = [];
        
        switch (type) {
        case "critical":
            cmd = ["notify-send", "-u", "critical", "-a", "Zenith Shell", 
                   "Critical Alert", "This is a critical test notification that requires your attention!"];
            break;
        case "actions":
            cmd = ["notify-send", "-a", "Zenith Shell", "-A", "open=Open", "-A", "dismiss=Dismiss",
                   "Notification with Actions", "This notification has action buttons you can click."];
            break;
        case "long":
            cmd = ["notify-send", "-a", "Zenith Shell",
                   "Long Content Notification", 
                   "This is a longer notification body to test how the popup handles multiple lines of text. It should wrap nicely and show an ellipsis if it exceeds the maximum line count."];
            break;
        case "low":
            cmd = ["notify-send", "-u", "low", "-a", "Zenith Shell",
                   "Low Priority", "This is a low priority notification."];
            break;
        default:
            cmd = ["notify-send", "-a", "Zenith Shell",
                   "Test Notification", "This is a test notification from Zenith Shell. Looking good! 🎉"];
            break;
        }
        
        Quickshell.execDetached(cmd);
    }

    // Send multiple test notifications
    function sendTestNotificationBurst(count) {
        count = count || 3;
        var types = ["normal", "critical", "actions", "long", "low"];
        
        for (var i = 0; i < count; i++) {
            var type = types[i % types.length];
            // Stagger the notifications slightly
            Qt.callLater(function(t) {
                return function() { sendTestNotification(t); };
            }(type));
        }
    }
}
