pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

// Battery Notifier - Sends system notifications for battery events
Singleton {
    id: batteryNotifier

    // Connect to BatteryService signals
    Connections {
        target: BatteryService

        function onChargingStarted() {
            batteryNotifier.sendNotification(
                "Power Connected",
                "Battery is now charging (" + BatteryService.percentage + "%)",
                "battery_charging_full",
                "normal"
            )
        }

        function onChargingStopped() {
            batteryNotifier.sendNotification(
                "Power Disconnected",
                "Battery is now on battery power (" + BatteryService.percentage + "%)",
                "battery_std",
                "normal"
            )
        }

        function onLowBattery(percent) {
            batteryNotifier.sendNotification(
                "Low Battery",
                "Battery is at " + percent + "%. Please plug in your charger.",
                "battery_alert",
                "critical"
            )
        }

        function onCriticalBattery(percent) {
            batteryNotifier.sendNotification(
                "Critical Battery",
                "Battery is at " + percent + "%! System may shut down soon.",
                "battery_0_bar",
                "critical"
            )
        }
    }

    // Notification sender process
    Process {
        id: notifyProcess
        property string title: ""
        property string body: ""
        property string urgency: "normal"
        
        command: ["notify-send", 
            "-a", "Zenith Shell",
            "-u", urgency,
            "-i", "battery",
            "-h", "string:x-canonical-private-synchronous:battery",
            title,
            body
        ]
    }

    function sendNotification(title: string, body: string, icon: string, urgency: string): void {
        notifyProcess.title = title
        notifyProcess.body = body
        notifyProcess.urgency = urgency || "normal"
        notifyProcess.command = [
            "notify-send",
            "-a", "Zenith Shell",
            "-u", notifyProcess.urgency,
            "-i", "battery",
            "-h", "string:x-canonical-private-synchronous:battery",
            title,
            body
        ]
        notifyProcess.running = true
    }
}
