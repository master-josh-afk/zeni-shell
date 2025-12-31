pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Brightness Service using brightnessctl
// Optimized for responsive OSD updates
Singleton {
    id: brightnessService

    // Properties
    property int brightness: 0
    property int maxBrightness: 100
    property string device: ""

    // Custom signal for UI updates (renamed to avoid conflict with auto-generated signal)
    signal brightnessUpdated

    Component.onCompleted: {
        refresh();
    }

    // Fast polling timer - 500ms for responsive updates
    Timer {
        id: pollTimer
        interval: 500
        running: true
        repeat: true
        onTriggered: brightnessService.refresh()
    }

    // Get current brightness percentage
    Process {
        id: brightnessProcess
        command: ["brightnessctl", "-m"]
        stdout: SplitParser {
            onRead: data => {
                // Output format: device,class,current,percentage,max
                // e.g., "intel_backlight,backlight,1000,50%,2000"
                const parts = data.trim().split(",");
                if (parts.length >= 4) {
                    brightnessService.device = parts[0];
                    // Parse percentage (remove % sign)
                    const pctStr = parts[3].replace("%", "");
                    const newBrightness = parseInt(pctStr) || 0;
                    if (parts.length >= 5) {
                        brightnessService.maxBrightness = parseInt(parts[4]) || 100;
                    }
                    if (brightnessService.brightness !== newBrightness) {
                        brightnessService.brightness = newBrightness;
                        brightnessService.brightnessUpdated();
                    }
                }
            }
        }
    }

    // Set brightness process
    Process {
        id: setBrightnessProcess
        property int targetBrightness: 0
        command: ["brightnessctl", "set", targetBrightness.toString() + "%"]
        onExited: {
            // Refresh to confirm actual value
            brightnessService.refresh();
        }
    }

    // Increase brightness process
    Process {
        id: increaseBrightnessProcess
        property int amount: 5
        command: ["brightnessctl", "set", "+" + amount.toString() + "%"]
        onExited: {
            brightnessService.refresh();
        }
    }

    // Decrease brightness process
    Process {
        id: decreaseBrightnessProcess
        property int amount: 5
        command: ["brightnessctl", "set", amount.toString() + "%-"]
        onExited: {
            brightnessService.refresh();
        }
    }

    function refresh() {
        brightnessProcess.running = true;
    }

    function setBrightness(val) {
        const clamped = Math.max(1, Math.min(100, Math.round(val)));
        setBrightnessProcess.targetBrightness = clamped;
        setBrightnessProcess.command = ["brightnessctl", "set", clamped.toString() + "%"];

        // Immediately update for responsive UI
        brightness = clamped;
        brightnessUpdated();

        setBrightnessProcess.running = true;
    }

    function increase(amount) {
        const step = amount || 5;
        const newVal = Math.min(100, brightness + step);

        // Immediately update for responsive UI
        brightness = newVal;
        brightnessUpdated();

        increaseBrightnessProcess.amount = step;
        increaseBrightnessProcess.command = ["brightnessctl", "set", "+" + step.toString() + "%"];
        increaseBrightnessProcess.running = true;
    }

    function decrease(amount) {
        const step = amount || 5;
        const newVal = Math.max(1, brightness - step);

        // Immediately update for responsive UI
        brightness = newVal;
        brightnessUpdated();

        decreaseBrightnessProcess.amount = step;
        decreaseBrightnessProcess.command = ["brightnessctl", "set", step.toString() + "%-"];
        decreaseBrightnessProcess.running = true;
    }
}
