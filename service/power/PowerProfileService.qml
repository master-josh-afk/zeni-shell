pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    id: root

    // Use internal property to hold state
    property int profile: PowerProfile.Balanced
    
    // Simulate availability since we use CLI
    readonly property bool available: true

    // Zenith Performance Mode
    property bool zenithPerformanceMode: false

    Component.onCompleted: {
        init()
    }

    // Polling and initialization
    Process {
        id: getter
        command: ["powerprofilesctl", "get"]
        stdout: SplitParser {
            onRead: (data) => {
                const val = data.trim()
                if (val === "performance") root.profile = PowerProfile.Performance
                else if (val === "balanced") root.profile = PowerProfile.Balanced
                else if (val === "power-saver") root.profile = PowerProfile.PowerSaver
            }
        }
    }

    Timer {
         interval: 5000
         running: true
         repeat: true
         onTriggered: getter.running = true
    }

    // Seth process
    Process {
        id: setter
        property string mode: "balanced"
        command: ["powerprofilesctl", "set", mode]
    }

    function init() {
        console.log("PowerProfileService: Service started (CLI mode)")
        getter.running = true
    }

    function getName(p) {
        const prof = (p !== undefined) ? p : profile;
        switch (prof) {
            case PowerProfile.Performance: return "Performance";
            case PowerProfile.Balanced: return "Balanced";
            case PowerProfile.PowerSaver: return "Power saver";
            default: return "Unknown";
        }
    }

    function getIcon(p) {
        const prof = (p !== undefined) ? p : profile;
        switch (prof) {
            case PowerProfile.Performance: return "speed";
            case PowerProfile.Balanced: return "balance";
            case PowerProfile.PowerSaver: return "eco";
            default: return "balance";
        }
    }

    function setProfile(p) {
        var mode = "balanced"
        if (p === PowerProfile.Performance) mode = "performance"
        else if (p === PowerProfile.PowerSaver) mode = "power-saver"
        
        // Optimistic update
        root.profile = p
        
        setter.mode = mode
        setter.running = true
        
        console.log("Setting power profile to: " + mode)
    }

    function cycleProfile() {
        const current = root.profile;
        if (current === PowerProfile.Performance)
            setProfile(PowerProfile.PowerSaver);
        else if (current === PowerProfile.Balanced)
            setProfile(PowerProfile.Performance);
        else if (current === PowerProfile.PowerSaver)
            setProfile(PowerProfile.Balanced);
    }

    function isDefault() {
        return (profile === PowerProfile.Balanced);
    }

    // Zenith Mode Logic
    function toggleZenithPerformance() {
        zenithPerformanceMode = !zenithPerformanceMode;
    }

    function setZenithPerformance(value) {
        zenithPerformanceMode = value;
    }

    onZenithPerformanceModeChanged: {
        if (zenithPerformanceMode) {
            console.log("Zenith performance mode enabled");
            // Optionally force performance
            setProfile(PowerProfile.Performance);
        } else {
            console.log("Zenith performance mode disabled");
            // Optionally revert to balanced
            setProfile(PowerProfile.Balanced);
        }
    }
}
