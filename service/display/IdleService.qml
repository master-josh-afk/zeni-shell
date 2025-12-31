pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    
    // ===== Properties =====
    property bool enabled: true
    property int timeoutSeconds: 60
    property bool lockOnTimeout: true
    property bool lockOnSuspend: true
    
    // Internal state
    property bool isIdle: false
    
    // Signals
    signal lockRequested()
    signal idleStarted()
    signal idleEnded()
    
    // swayidle process - event-based idle detection for Wayland
    Process {
        id: swayidleProcess
        running: root.enabled && root.timeoutSeconds > 0
        
        command: [
            "swayidle", "-w",
            "timeout", root.timeoutSeconds.toString(), "echo IDLE",
            "resume", "echo RESUME"
        ]
        
        stdout: SplitParser {
            onRead: data => {
                let msg = data.trim()
                if (msg === "IDLE") {
                    root.isIdle = true
                    console.log("IdleService: Idle timeout reached")
                    root.idleStarted()
                    if (root.lockOnTimeout) {
                        root.lockRequested()
                    }
                } else if (msg === "RESUME") {
                    root.isIdle = false
                    console.log("IdleService: User activity detected")
                    root.idleEnded()
                }
            }
        }
        
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0 && root.enabled) {
                console.warn("IdleService: swayidle exited with code", exitCode)
            }
        }
    }

    // Manual lock function
    function lock() {
        lockRequested()
    }
    
    // Restart swayidle when timeout changes
    onTimeoutSecondsChanged: {
        if (swayidleProcess.running) {
            swayidleProcess.running = false
            swayidleProcess.running = true
        }
        isIdle = false
    }
    
    onEnabledChanged: {
        console.log("IdleService: enabled changed to", enabled)
        isIdle = false
    }
    
    Component.onCompleted: {
        console.log("IdleService: Initialized with swayidle, timeout", timeoutSeconds, "seconds")
    }
    
    Component.onDestruction: {
        if (swayidleProcess.running) {
            swayidleProcess.signal(15) // SIGTERM
        }
    }
}
