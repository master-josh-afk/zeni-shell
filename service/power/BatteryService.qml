pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Battery Service using direct sysfs access for fast performance
Singleton {
    id: batteryService

    // Properties
    property int percentage: 0
    property bool charging: false
    property string status: "Unknown"
    property int timeToEmpty: 0  // minutes
    property int timeToFull: 0   // minutes
    property double energyRate: 0  // Watts
    property double capacity: 100  // Health %
    property double energyFull: 0  // Wh
    property double energyFullDesign: 0  // Wh
    property double energyNow: 0   // Wh
    property int cycleCount: 0
    property string manufacturer: ""
    property string model: ""
    property string technology: ""
    property double voltage: 0  // V
    property double wearLevel: 0  // %

    // Notification tracking
    property bool _previousCharging: false
    property bool _lowBatteryNotified: false
    property bool _criticalBatteryNotified: false
    property int lowBatteryThreshold: 20
    property int criticalBatteryThreshold: 10
    property bool _initialized: false

    // Signals for notifications
    signal chargingStarted()
    signal chargingStopped()
    signal lowBattery(int percent)
    signal criticalBattery(int percent)

    // Internal values for calculation
    property double _energyNowRaw: 0
    property double _energyFullRaw: 0
    property double _energyFullDesignRaw: 0
    property double _powerNowRaw: 0
    property double _voltageNowRaw: 0
    property double _chargeNowRaw: 0
    property double _chargeFullRaw: 0
    property double _chargeFullDesignRaw: 0
    property double _currentNowRaw: 0
    property bool _useChargeValues: false

    // Computed properties
    property string timeRemainingText: {
        var mins = charging ? timeToFull : timeToEmpty
        if (mins <= 0) return "--"
        var hours = Math.floor(mins / 60)
        var minutes = mins % 60
        if (hours > 0) return hours + "h " + minutes + "m"
        return minutes + "m"
    }

    property string powerText: energyRate > 0 ? energyRate.toFixed(1) + " W" : "--"

    Component.onCompleted: {
        refresh()
    }

    // Timer for periodic updates - can be faster since sysfs is quick
    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: batteryService.refresh()
    }

    // Read status
    Process {
        id: statusProc
        command: ["cat", "/sys/class/power_supply/BAT0/status"]
        property string output: ""
        stdout: SplitParser {
            onRead: data => statusProc.output = data.trim()
        }
        onExited: {
            var state = statusProc.output.toLowerCase()
            batteryService.status = statusProc.output
            var isCharging = (state === "charging" || state === "full")
            
            // Detect charging state changes
            if (batteryService._initialized) {
                if (isCharging && !batteryService._previousCharging) {
                    batteryService.chargingStarted()
                    // Reset low battery notifications when charging
                    batteryService._lowBatteryNotified = false
                    batteryService._criticalBatteryNotified = false
                } else if (!isCharging && batteryService._previousCharging) {
                    batteryService.chargingStopped()
                }
            }
            
            batteryService._previousCharging = isCharging
            batteryService.charging = isCharging
            batteryService._initialized = true
        }
    }

    // Read capacity (percentage)
    Process {
        id: capacityProc
        command: ["cat", "/sys/class/power_supply/BAT0/capacity"]
        property string output: ""
        stdout: SplitParser {
            onRead: data => capacityProc.output = data.trim()
        }
        onExited: {
            var newPercent = parseInt(capacityProc.output) || 0
            batteryService.percentage = newPercent
            
            // Check for low battery (only when not charging)
            if (!batteryService.charging && batteryService._initialized) {
                // Critical battery warning
                if (newPercent <= batteryService.criticalBatteryThreshold && !batteryService._criticalBatteryNotified) {
                    batteryService.criticalBattery(newPercent)
                    batteryService._criticalBatteryNotified = true
                }
                // Low battery warning
                else if (newPercent <= batteryService.lowBatteryThreshold && !batteryService._lowBatteryNotified) {
                    batteryService.lowBattery(newPercent)
                    batteryService._lowBatteryNotified = true
                }
            }
        }
    }

    // Read cycle count
    Process {
        id: cycleProc
        command: ["cat", "/sys/class/power_supply/BAT0/cycle_count"]
        property string output: ""
        stdout: SplitParser {
            onRead: data => cycleProc.output = data.trim()
        }
        onExited: {
            batteryService.cycleCount = parseInt(cycleProc.output) || 0
        }
    }

    // Read manufacturer
    Process {
        id: mfgProc
        command: ["cat", "/sys/class/power_supply/BAT0/manufacturer"]
        property string output: ""
        stdout: SplitParser {
            onRead: data => mfgProc.output = data.trim()
        }
        onExited: {
            batteryService.manufacturer = mfgProc.output
        }
    }

    // Read model
    Process {
        id: modelProc
        command: ["cat", "/sys/class/power_supply/BAT0/model_name"]
        property string output: ""
        stdout: SplitParser {
            onRead: data => modelProc.output = data.trim()
        }
        onExited: {
            batteryService.model = modelProc.output
        }
    }

    // Read technology
    Process {
        id: techProc
        command: ["cat", "/sys/class/power_supply/BAT0/technology"]
        property string output: ""
        stdout: SplitParser {
            onRead: data => techProc.output = data.trim()
        }
        onExited: {
            batteryService.technology = techProc.output
        }
    }

    // Read energy values using a single shell command for speed
    Process {
        id: energyProc
        command: ["sh", "-c", "cat /sys/class/power_supply/BAT0/energy_now /sys/class/power_supply/BAT0/energy_full /sys/class/power_supply/BAT0/energy_full_design /sys/class/power_supply/BAT0/power_now /sys/class/power_supply/BAT0/voltage_now 2>/dev/null || echo 'USE_CHARGE'"]
        property string output: ""
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: data => energyProc.output += data + "\n"
        }
        onStarted: { output = "" }
        onExited: {
            var lines = energyProc.output.trim().split("\n")
            if (lines[0] === "USE_CHARGE" || lines.length < 5) {
                batteryService._useChargeValues = true
                chargeProc.running = true
            } else {
                batteryService._useChargeValues = false
                batteryService._energyNowRaw = parseFloat(lines[0]) || 0
                batteryService._energyFullRaw = parseFloat(lines[1]) || 0
                batteryService._energyFullDesignRaw = parseFloat(lines[2]) || 0
                batteryService._powerNowRaw = parseFloat(lines[3]) || 0
                batteryService._voltageNowRaw = parseFloat(lines[4]) || 0
                batteryService.calculateValues()
            }
        }
    }

    // Fallback: Read charge values if energy values not available
    Process {
        id: chargeProc
        command: ["sh", "-c", "cat /sys/class/power_supply/BAT0/charge_now /sys/class/power_supply/BAT0/charge_full /sys/class/power_supply/BAT0/charge_full_design /sys/class/power_supply/BAT0/current_now /sys/class/power_supply/BAT0/voltage_now 2>/dev/null"]
        property string output: ""
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: data => chargeProc.output += data + "\n"
        }
        onStarted: { output = "" }
        onExited: {
            var lines = chargeProc.output.trim().split("\n")
            if (lines.length >= 5) {
                batteryService._chargeNowRaw = parseFloat(lines[0]) || 0
                batteryService._chargeFullRaw = parseFloat(lines[1]) || 0
                batteryService._chargeFullDesignRaw = parseFloat(lines[2]) || 0
                batteryService._currentNowRaw = parseFloat(lines[3]) || 0
                batteryService._voltageNowRaw = parseFloat(lines[4]) || 0

                // Convert charge to energy using voltage
                if (batteryService._voltageNowRaw > 0) {
                    batteryService._energyNowRaw = (batteryService._chargeNowRaw * batteryService._voltageNowRaw) / 1000000
                    batteryService._energyFullRaw = (batteryService._chargeFullRaw * batteryService._voltageNowRaw) / 1000000
                    batteryService._energyFullDesignRaw = (batteryService._chargeFullDesignRaw * batteryService._voltageNowRaw) / 1000000
                    batteryService._powerNowRaw = (batteryService._currentNowRaw * batteryService._voltageNowRaw) / 1000000
                }
                batteryService.calculateValues()
            }
        }
    }

    function calculateValues() {
        // Convert from µWh to Wh (or already converted if using charge values)
        if (!_useChargeValues) {
            energyNow = _energyNowRaw / 1000000
            energyFull = _energyFullRaw / 1000000
            energyFullDesign = _energyFullDesignRaw / 1000000
            energyRate = _powerNowRaw / 1000000
            voltage = _voltageNowRaw / 1000000
        } else {
            energyNow = _energyNowRaw / 1000000
            energyFull = _energyFullRaw / 1000000
            energyFullDesign = _energyFullDesignRaw / 1000000
            energyRate = _powerNowRaw / 1000000
            voltage = _voltageNowRaw / 1000000
        }

        // Calculate health/capacity
        if (energyFullDesign > 0) {
            capacity = (energyFull / energyFullDesign) * 100
            wearLevel = (1 - energyFull / energyFullDesign) * 100
        }

        // Calculate time remaining
        if (energyRate > 0) {
            if (status.toLowerCase() === "discharging") {
                timeToEmpty = Math.round((energyNow / energyRate) * 60)
                timeToFull = 0
            } else if (charging) {
                var remaining = energyFull - energyNow
                timeToFull = Math.round((remaining / energyRate) * 60)
                timeToEmpty = 0
            }
        } else {
            timeToEmpty = 0
            timeToFull = 0
        }
    }

    function refresh() {
        statusProc.running = true
        capacityProc.running = true
        cycleProc.running = true
        mfgProc.running = true
        modelProc.running = true
        techProc.running = true
        energyProc.running = true
    }
}
