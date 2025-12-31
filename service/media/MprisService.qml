pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Item {
    id: root

    // Make it zero-size since this is a service
    width: 0
    height: 0
    visible: false

    // ========================================
    // Active Player Tracking
    // ========================================

    property MprisPlayer activePlayer: null
    property bool hasPlayer: activePlayer !== null

    // ========================================
    // Playback State
    // ========================================

    readonly property bool isPlaying: activePlayer ? activePlayer.playbackState === MprisPlaybackState.Playing : false
    readonly property bool isPaused: activePlayer ? activePlayer.playbackState === MprisPlaybackState.Paused : false
    readonly property bool isStopped: activePlayer ? activePlayer.playbackState === MprisPlaybackState.Stopped : false

    // ========================================
    // Track Information
    // ========================================

    readonly property string trackTitle: activePlayer ? (activePlayer.trackTitle || "") : ""
    readonly property string trackArtist: activePlayer ? (activePlayer.trackArtist || "") : ""
    readonly property string trackAlbum: activePlayer ? (activePlayer.trackAlbum || "") : ""
    readonly property string trackArtUrl: activePlayer ? (activePlayer.trackArtUrl || "") : ""

    readonly property real trackLength: activePlayer ? (activePlayer.length || 0) : 0
    readonly property real trackPosition: activePlayer ? (activePlayer.position || 0) : 0
    readonly property real positionPercent: trackLength > 0 ? (trackPosition / trackLength) * 100 : 0

    // ========================================
    // Player Information
    // ========================================

    readonly property string playerName: activePlayer ? (activePlayer.identity || "") : ""
    readonly property string playerDesktopEntry: activePlayer ? (activePlayer.desktopEntry || "") : ""

    readonly property string playerIcon: {
        if (!activePlayer)
            return "music_note";

        const entry = (activePlayer.desktopEntry || "").toLowerCase();
        const name = (activePlayer.identity || "").toLowerCase();

        if (entry.includes("spotify") || name.includes("spotify"))
            return "graphic_eq";
        if (entry.includes("firefox") || name.includes("firefox"))
            return "language";
        if (entry.includes("chrome") || entry.includes("chromium"))
            return "language";
        if (entry.includes("vlc"))
            return "movie";
        if (entry.includes("mpv"))
            return "play_circle";
        return "music_note";
    }

    // ========================================
    // Capabilities
    // ========================================

    readonly property bool canPlay: activePlayer ? (activePlayer.canPlay || false) : false
    readonly property bool canPause: activePlayer ? (activePlayer.canPause || false) : false
    readonly property bool canTogglePlaying: activePlayer ? (activePlayer.canTogglePlaying || false) : false
    readonly property bool canGoNext: activePlayer ? (activePlayer.canGoNext || false) : false
    readonly property bool canGoPrevious: activePlayer ? (activePlayer.canGoPrevious || false) : false
    readonly property bool canSeek: activePlayer ? (activePlayer.canSeek || false) : false
    readonly property bool canControl: activePlayer ? (activePlayer.canControl || false) : false

    readonly property bool shuffleSupported: activePlayer ? (activePlayer.shuffleSupported || false) : false
    readonly property bool shuffle: activePlayer ? (activePlayer.shuffle || false) : false
    readonly property bool loopSupported: activePlayer ? (activePlayer.loopSupported || false) : false
    readonly property int loopState: activePlayer ? (activePlayer.loopState || MprisLoopState.None) : MprisLoopState.None

    // ========================================
    // Player Tracking via Repeater
    // ========================================

    Repeater {
        id: playerRepeater
        model: Mpris.players

        Item {
            id: playerItem
            required property MprisPlayer modelData

            Component.onCompleted: {
                // Set as active player if we don't have one, or if this one is playing
                if (!root.activePlayer || modelData.playbackState === MprisPlaybackState.Playing) {
                    root.activePlayer = modelData;
                }
            }

            Component.onDestruction: {
                if (root.activePlayer === modelData) {
                    root.activePlayer = null;
                    // Try to find another player
                    root.findNextPlayer();
                }
            }

            Connections {
                target: modelData
                function onPlaybackStateChanged() {
                    // If this player started playing, make it active
                    if (modelData.playbackState === MprisPlaybackState.Playing) {
                        root.activePlayer = modelData;
                    }
                }
            }
        }
    }

    function findNextPlayer() {
        for (let i = 0; i < playerRepeater.count; i++) {
            const item = playerRepeater.itemAt(i);
            if (item && item.modelData) {
                root.activePlayer = item.modelData;
                return;
            }
        }
    }

    // ========================================
    // Playback Control Functions
    // ========================================

    function play() {
        if (activePlayer && activePlayer.canPlay) {
            activePlayer.play();
        }
    }

    function pause() {
        if (activePlayer && activePlayer.canPause) {
            activePlayer.pause();
        }
    }

    function togglePlaying() {
        if (activePlayer && activePlayer.canTogglePlaying) {
            activePlayer.togglePlaying();
        }
    }

    function next() {
        if (activePlayer && activePlayer.canGoNext) {
            activePlayer.next();
        }
    }

    function previous() {
        if (activePlayer && activePlayer.canGoPrevious) {
            activePlayer.previous();
        }
    }

    function stop() {
        if (activePlayer && activePlayer.canControl) {
            activePlayer.stop();
        }
    }

    function seek(offsetSeconds) {
        if (activePlayer && activePlayer.canSeek) {
            activePlayer.seek(offsetSeconds);
        }
    }

    function setPosition(seconds) {
        if (activePlayer && activePlayer.positionSupported && activePlayer.canSeek) {
            activePlayer.position = seconds;
        }
    }

    function setPositionPercent(percent) {
        if (trackLength > 0) {
            setPosition((percent / 100) * trackLength);
        }
    }

    // ========================================
    // Shuffle & Loop Controls
    // ========================================

    function toggleShuffle() {
        if (activePlayer && shuffleSupported && canControl) {
            activePlayer.shuffle = !activePlayer.shuffle;
        }
    }

    function cycleLoopState() {
        if (activePlayer && loopSupported && canControl) {
            switch (activePlayer.loopState) {
            case MprisLoopState.None:
                activePlayer.loopState = MprisLoopState.Playlist;
                break;
            case MprisLoopState.Playlist:
                activePlayer.loopState = MprisLoopState.Track;
                break;
            case MprisLoopState.Track:
                activePlayer.loopState = MprisLoopState.None;
                break;
            }
        }
    }

    // ========================================
    // Utility Functions
    // ========================================

    function formatTime(seconds) {
        if (isNaN(seconds) || seconds < 0)
            return "0:00";

        const mins = Math.floor(seconds / 60);
        const secs = Math.floor(seconds % 60);
        return mins + ":" + (secs < 10 ? "0" : "") + secs;
    }

    readonly property string formattedPosition: formatTime(trackPosition)
    readonly property string formattedLength: formatTime(trackLength)

    // ========================================
    // Position Update Timer
    // ========================================

    Timer {
        interval: 1000
        running: root.isPlaying
        repeat: true
        onTriggered: {
            if (root.activePlayer) {
                root.activePlayer.positionChanged();
            }
        }
    }

    // ========================================
    // Player Switching
    // ========================================

    function setActivePlayer(player) {
        if (player) {
            root.activePlayer = player;
        }
    }

    function getPlayerAt(index) {
        if (index >= 0 && index < playerRepeater.count) {
            const item = playerRepeater.itemAt(index);
            return item ? item.modelData : null;
        }
        return null;
    }

    readonly property int playerCount: playerRepeater.count
}
