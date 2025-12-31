pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Volume Service using pactl/pamixer for PulseAudio/PipeWire
// Optimized for responsive OSD updates
Singleton {
    id: volumeService

    // Properties
    property int volume: 0
    property bool muted: false
    property int micVolume: 0
    property bool micMuted: false
    property string outputName: "Audio"
    property string inputName: "Microphone"

    // Custom signals for UI updates (renamed to avoid conflict with auto-generated signals)
    signal volumeUpdated
    signal muteUpdated
    signal micVolumeUpdated
    signal micMuteUpdated

    Component.onCompleted: {
        refresh();
    }

    // Fast polling timer - 500ms for responsive updates
    Timer {
        id: pollTimer
        interval: 500
        running: true
        repeat: true
        onTriggered: volumeService.refresh()
    }

    // Get sink volume
    Process {
        id: volumeProcess
        command: ["pamixer", "--get-volume"]
        stdout: SplitParser {
            onRead: data => {
                const newVol = parseInt(data.trim()) || 0;
                if (volumeService.volume !== newVol) {
                    volumeService.volume = newVol;
                    volumeService.volumeUpdated();
                }
            }
        }
    }

    // Get mute status
    Process {
        id: muteProcess
        command: ["pamixer", "--get-mute"]
        stdout: SplitParser {
            onRead: data => {
                const newMuted = (data.trim() === "true");
                if (volumeService.muted !== newMuted) {
                    volumeService.muted = newMuted;
                    volumeService.muteUpdated();
                }
            }
        }
    }

    // Get mic volume
    Process {
        id: micVolumeProcess
        command: ["pamixer", "--source", "@DEFAULT_SOURCE@", "--get-volume"]
        stdout: SplitParser {
            onRead: data => {
                const newVol = parseInt(data.trim()) || 0;
                if (volumeService.micVolume !== newVol) {
                    volumeService.micVolume = newVol;
                    volumeService.micVolumeUpdated();
                }
            }
        }
    }

    // Get mic mute status
    Process {
        id: micMuteProcess
        command: ["pamixer", "--source", "@DEFAULT_SOURCE@", "--get-mute"]
        stdout: SplitParser {
            onRead: data => {
                const newMuted = (data.trim() === "true");
                if (volumeService.micMuted !== newMuted) {
                    volumeService.micMuted = newMuted;
                    volumeService.micMuteUpdated();
                }
            }
        }
    }

    // Set volume process
    Process {
        id: setVolumeProcess
        property int targetVolume: 0
        command: ["pamixer", "--set-volume", targetVolume.toString()]
        onExited: {
            volumeService.refresh();
        }
    }

    // Toggle mute process
    Process {
        id: toggleMuteProcess
        command: ["pamixer", "--toggle-mute"]
        onExited: {
            volumeService.refresh();
        }
    }

    // Set mic volume process
    Process {
        id: setMicVolumeProcess
        property int targetVolume: 0
        command: ["pamixer", "--source", "@DEFAULT_SOURCE@", "--set-volume", targetVolume.toString()]
        onExited: {
            volumeService.refresh();
        }
    }

    // Toggle mic mute process
    Process {
        id: toggleMicMuteProcess
        command: ["pamixer", "--source", "@DEFAULT_SOURCE@", "--toggle-mute"]
        onExited: {
            volumeService.refresh();
        }
    }

    function refresh() {
        volumeProcess.running = true;
        muteProcess.running = true;
        micVolumeProcess.running = true;
        micMuteProcess.running = true;
    }

    function setVolume(val) {
        const clamped = Math.max(0, Math.min(100, Math.round(val)));
        setVolumeProcess.targetVolume = clamped;
        setVolumeProcess.command = ["pamixer", "--set-volume", clamped.toString()];

        // Immediately update for responsive UI
        volume = clamped;
        volumeUpdated();

        setVolumeProcess.running = true;
    }

    function toggleMute() {
        // Immediately update for responsive UI
        muted = !muted;
        muteUpdated();

        toggleMuteProcess.running = true;
    }

    function setMicVolume(val) {
        const clamped = Math.max(0, Math.min(100, Math.round(val)));
        setMicVolumeProcess.targetVolume = clamped;
        setMicVolumeProcess.command = ["pamixer", "--source", "@DEFAULT_SOURCE@", "--set-volume", clamped.toString()];

        // Immediately update for responsive UI
        micVolume = clamped;
        micVolumeUpdated();

        setMicVolumeProcess.running = true;
    }

    function toggleMicMute() {
        // Immediately update for responsive UI
        micMuted = !micMuted;
        micMuteUpdated();

        toggleMicMuteProcess.running = true;
    }

    // Increase volume by amount (default 5)
    function increase(amount) {
        const step = amount || 5;
        setVolume(volume + step);
    }

    // Decrease volume by amount (default 5)
    function decrease(amount) {
        const step = amount || 5;
        setVolume(volume - step);
    }
}
