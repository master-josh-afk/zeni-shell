pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // Recording state
    property bool isRecording: false
    property int recordingDuration: 0
    property string currentFile: ""
    property string lastRecording: ""

    // Settings
    property string outputDir: Quickshell.env("HOME") + "/Videos/Recordings"
    property string format: "mp4"
    property int fps: 60
    property bool recordAudio: true
    property bool showCursor: true
    property string quality: "very_high"

    property bool recorderAvailable: checkRecorder.available

    // Recording timer
    property var durationTimer: Timer {
        interval: 1000
        repeat: true
        running: root.isRecording
        onTriggered: root.recordingDuration++
    }

    // Format duration as MM:SS or HH:MM:SS
    function formatDuration(seconds) {
        var hrs = Math.floor(seconds / 3600)
        var mins = Math.floor((seconds % 3600) / 60)
        var secs = seconds % 60
        if (hrs > 0) {
            return hrs.toString().padStart(2, '0') + ":" +
                   mins.toString().padStart(2, '0') + ":" +
                   secs.toString().padStart(2, '0')
        }
        return mins.toString().padStart(2, '0') + ":" +
               secs.toString().padStart(2, '0')
    }

    // Ensure output directory exists
    property var mkdirProcess: Process {
        command: ["mkdir", "-p", root.outputDir]
    }

    // Main recording process
    property var recordProcess: Process {
        onExited: function(code, status) {
            console.log("gpu-screen-recorder exited with code:", code)
            root.isRecording = false
            if (root.currentFile !== "") {
                root.lastRecording = root.currentFile
                root.sendNotification()
            }
            root.currentFile = ""
        }
    }

    // Send notification when recording is saved
    function sendNotification() {
        var filename = lastRecording.split("/").pop()
        notifyProcess.command = [
            "notify-send",
            "-i", "video-x-generic",
            "-a", "Screen Recorder",
            "Recording Saved",
            "Saved to " + filename
        ]
        notifyProcess.running = true
    }

    property var notifyProcess: Process {}

    // Check if gpu-screen-recorder is available
    property var checkRecorder: Process {
        command: ["which", "gpu-screen-recorder"]
        property bool available: false

        stdout: SplitParser {
            onRead: data => {
                if (data.trim() !== "") {
                    checkRecorder.available = true
                }
            }
        }

        Component.onCompleted: running = true
    }

    // Start full screen recording
    function startRecording() {
        if (isRecording) return

        mkdirProcess.running = true

        var timestamp = Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss")
        currentFile = outputDir + "/recording_" + timestamp + "." + format

        var cmd = ["gpu-screen-recorder"]
        cmd.push("-w", "screen")
        cmd.push("-f", fps.toString())
        cmd.push("-q", quality)
        cmd.push("-c", format)
        cmd.push("-cursor", showCursor ? "yes" : "no")
        
        if (recordAudio) {
            cmd.push("-a", "default_output")
        }

        cmd.push("-o", currentFile)

        console.log("Starting recording:", cmd.join(" "))
        recordProcess.command = cmd
        recordProcess.running = true
        isRecording = true
        recordingDuration = 0
    }

    // Start region recording with slurp (FIXED FOR NIRI)
    function startRegionRecording() {
        if (isRecording) return
        console.log("Starting region selection in 200ms...")
        slurpDelayTimer.start()
    }

    // Temp file to store slurp result
    property string slurpTempFile: "/tmp/qs-slurp-region"

    property var slurpDelayTimer: Timer {
        interval: 200
        repeat: false
        onTriggered: {
            console.log("Launching slurp in background...")
            slurpProcess.running = true
        }
    }

    property var slurpProcess: Process {
        // Run slurp in background, wait for it to finish, then signal done
        command: ["sh", "-c", "slurp > /tmp/qs-slurp-region 2>&1 & SLURP_PID=$!; wait $SLURP_PID; echo done"]
        
        stdout: SplitParser {
            onRead: data => {
                console.log("Slurp shell output:", data)
                if (data.trim() === "done") {
                    // Wait a bit more to ensure file is written
                    slurpReadTimer.start()
                }
            }
        }

        onExited: function(code, status) {
            console.log("Slurp shell exited with code:", code)
        }
    }

    property var slurpReadTimer: Timer {
        interval: 100
        repeat: false
        onTriggered: {
            slurpReadProcess.running = true
        }
    }

    property var slurpReadProcess: Process {
        command: ["cat", "/tmp/qs-slurp-region"]
        
        stdout: SplitParser {
            onRead: data => {
                var region = data.trim()
                console.log("Slurp region from file:", region)
                if (region !== "" && region.indexOf("x") !== -1) {
                    root.startRecordingWithRegion(region)
                }
            }
        }
    }

    function startRecordingWithRegion(slurpRegion) {
        if (isRecording) return

        // Convert slurp format "X,Y WxH" to gpu-screen-recorder format "WxH+X+Y"
        // slurp output: "100,200 800x600"
        // gpu-screen-recorder needs: "800x600+100+200"
        var parts = slurpRegion.split(" ")
        if (parts.length !== 2) {
            console.log("Invalid slurp region format:", slurpRegion)
            return
        }

        var coords = parts[0].split(",")
        var size = parts[1]
        var region = size + "+" + coords[0] + "+" + coords[1]

        console.log("Converted region:", region)

        mkdirProcess.running = true

        var timestamp = Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss")
        currentFile = outputDir + "/recording_" + timestamp + "." + format

        var cmd = ["gpu-screen-recorder"]
        cmd.push("-w", "region")
        cmd.push("-region", region)
        cmd.push("-f", fps.toString())
        cmd.push("-q", quality)
        cmd.push("-c", format)
        cmd.push("-cursor", showCursor ? "yes" : "no")
        
        if (recordAudio) {
            cmd.push("-a", "default_output")
        }

        cmd.push("-o", currentFile)

        console.log("Starting region recording:", cmd.join(" "))
        recordProcess.command = cmd
        recordProcess.running = true
        isRecording = true
        recordingDuration = 0
    }

    // Stop recording
    function stopRecording() {
        if (!isRecording) return
        killProcess.command = ["pkill", "-INT", "-f", "gpu-screen-recorder"]
        killProcess.running = true
    }

    property var killProcess: Process {}

    // Open recordings folder
    function openRecordingsFolder() {
        openFolderProcess.command = ["xdg-open", outputDir]
        openFolderProcess.running = true
    }

    property var openFolderProcess: Process {}

    // Play last recording
    function playLastRecording() {
        if (lastRecording !== "") {
            playProcess.command = ["xdg-open", lastRecording]
            playProcess.running = true
        }
    }

    property var playProcess: Process {}

    // Setters
    function setFps(value) { fps = value }
    function setRecordAudio(value) { recordAudio = value }
    function setShowCursor(value) { showCursor = value }
    function setQuality(value) { quality = value }
}