pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import ".." as Service

Singleton {
    id: root

    property var lastCommand: []
    
    // Watch settings directly from SettingsService
    property bool isEnabled: Service.SettingsService.nightLightEnabled
    property int nightTemp: Service.SettingsService.nightLightTemp
    property int dayTemp: Service.SettingsService.dayLightTemp
    property bool autoSchedule: Service.SettingsService.nightLightAuto

    // React to setting changes
    onIsEnabledChanged: apply()
    onNightTempChanged: apply()
    onDayTempChanged: apply()
    onAutoScheduleChanged: apply()

    function apply() {
        console.log("NightLight Service status:", isEnabled ? "Active" : "Inactive");

        // Always kill existing wlsunset first
        killProcess.running = true;

        if (isEnabled) {
            // Start after a small delay to let kill complete
            startTimer.restart();
        }
    }
    
    Timer {
        id: startTimer
        interval: 150
        onTriggered: {
            var command = root.buildCommand();
            console.log("[NightLight] Starting wlsunset:", command.join(" "));
            runner.command = command;
            runner.running = true;
        }
    }
    
    Process {
        id: killProcess
        command: ["pkill", "-x", "wlsunset"]
        running: false
    }

    function buildCommand() {
        var cmd = ["wlsunset"];
        
        // Temperature settings
        cmd.push("-t", nightTemp.toString());
        cmd.push("-T", dayTemp.toString());

        if (autoSchedule) {
            // Auto schedule with location if available
            var lat = Service.LocationService.stableLatitude;
            var lon = Service.LocationService.stableLongitude;
            if (lat && lon) {
                cmd.push("-l", lat.toString());
                cmd.push("-L", lon.toString());
            } else {
                // Default coordinates if location not available
                cmd.push("-l", "48.8566");
                cmd.push("-L", "2.3522");
            }
            cmd.push("-d", "900"); // 15 min transition
        } else {
            // Manual mode - force night temperature immediately
            cmd.push("-S", "23:59");
            cmd.push("-s", "00:00");
            cmd.push("-d", "1");
        }

        return cmd;
    }

    Process {
        id: runner
        running: false
        command: ["wlsunset"]
        
        onStarted: console.log("[NightLight] wlsunset started")
        onExited: (code, status) => console.log("[NightLight] wlsunset exited, code:", code)
    }

    Component.onCompleted: {
        Qt.callLater(apply);
    }
}
