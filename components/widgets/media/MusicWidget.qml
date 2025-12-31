import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import "../../../service" as Service
import "../../theme"

// Material 3 Music Widget with Prev/Next Controls
// When no music is playing, the widget collapses to zero width
Rectangle {
    id: widget

    property MprisPlayer activePlayer: null
    property bool hasPlayer: activePlayer !== null

    // Collapse completely when no player
    width: hasPlayer ? contentRow.implicitWidth + 16 : 0
    height: hasPlayer ? 32 : 0
    visible: hasPlayer
    
    radius: 16
    color: widgetMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : (Service.SettingsService.showWidgetBackground ? M3Theme.m3SurfaceContainerHigh : "transparent")
    border.width: Service.SettingsService.showWidgetBackground ? 1 : 0
    border.color: Service.SettingsService.showWidgetBackground ? Qt.rgba(M3Theme.m3OutlineVariant.r, M3Theme.m3OutlineVariant.g, M3Theme.m3OutlineVariant.b, 0.5) : "transparent"

    Behavior on width {
        NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic }
    }
    
    Behavior on color {
        ColorAnimation { duration: M3Theme.animNormal }
    }

    // Player tracking - must be outside visual hierarchy
    Item {
        id: playerTracker
        visible: false
        
        Repeater {
            id: playerRepeater
            model: Mpris.players

            Item {
                required property MprisPlayer modelData

                Component.onCompleted: {
                    if (!widget.activePlayer || modelData.playbackState === MprisPlaybackState.Playing) {
                        widget.activePlayer = modelData;
                    }
                }

                Component.onDestruction: {
                    if (widget.activePlayer === modelData) {
                        widget.activePlayer = null;
                    }
                }

                Connections {
                    target: modelData
                    function onPlaybackStateChanged() {
                        if (modelData.playbackState === MprisPlaybackState.Playing) {
                            widget.activePlayer = modelData;
                        }
                    }
                }
            }
        }
    }

    property bool isPlaying: activePlayer && activePlayer.playbackState === MprisPlaybackState.Playing
    property string title: activePlayer ? (activePlayer.trackTitle || "Unknown") : ""
    property string artist: activePlayer ? (activePlayer.trackArtist || "") : ""
    property string artUrl: activePlayer ? (activePlayer.trackArtUrl || "") : ""
    property bool canNext: activePlayer ? (activePlayer.canGoNext || false) : false
    property bool canPrev: activePlayer ? (activePlayer.canGoPrevious || false) : false

    // Background MouseArea for hover detection
    MouseArea {
        id: widgetMA
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
    }

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: 6

        // Album art or visualizer
        Rectangle {
            id: albumArtContainer
            width: 24
            height: 24
            radius: 6
            anchors.verticalCenter: parent.verticalCenter
            color: M3Theme.m3SurfaceContainerHighest
            clip: true

            Image {
                id: artImg
                anchors.fill: parent
                anchors.margins: -1
                source: widget.artUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: status === Image.Ready
            }

            // Visualizer when playing (no art)
            Row {
                anchors.centerIn: parent
                spacing: 2
                visible: widget.isPlaying && artImg.status !== Image.Ready
                z: 2

                Repeater {
                    model: 3
                    Rectangle {
                        width: 2
                        height: barH
                        radius: 1
                        color: M3Theme.m3Primary
                        anchors.verticalCenter: parent.verticalCenter
                        
                        property real barH: 4
                        
                        SequentialAnimation on barH {
                            running: widget.isPlaying && widget.visible
                            loops: Animation.Infinite
                            NumberAnimation { to: 10; duration: 180 + index * 50; easing.type: Easing.OutQuad }
                            NumberAnimation { to: 3; duration: M3Theme.animMedium + index * 40; easing.type: Easing.InQuad }
                        }
                    }
                }
            }

            // Paused icon (no art)
            Text {
                anchors.centerIn: parent
                visible: !widget.isPlaying && artImg.status !== Image.Ready
                text: "music_note"
                font.family: "Material Symbols Outlined"
                font.pixelSize: 14
                color: M3Theme.m3OnSurfaceVariant
                z: 2
            }

            // Dark overlay when playing with art
            Rectangle {
                anchors.fill: parent
                color: "#000"
                opacity: 0.4
                visible: widget.isPlaying && artImg.status === Image.Ready
                z: 3
            }

            // Visualizer on art when playing
            Row {
                anchors.centerIn: parent
                spacing: 2
                visible: widget.isPlaying && artImg.status === Image.Ready
                z: 4

                Repeater {
                    model: 3
                    Rectangle {
                        width: 2
                        height: overlayH
                        radius: 1
                        color: "#fff"
                        anchors.verticalCenter: parent.verticalCenter
                        
                        property real overlayH: 4
                        
                        SequentialAnimation on overlayH {
                            running: widget.isPlaying && widget.visible
                            loops: Animation.Infinite
                            NumberAnimation { to: 10; duration: 180 + index * 50; easing.type: Easing.OutQuad }
                            NumberAnimation { to: 3; duration: M3Theme.animMedium + index * 40; easing.type: Easing.InQuad }
                        }
                    }
                }
            }
        }

        // Track info
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0
            
            Text {
                text: widget.title
                font.family: M3Theme.fontFamily
                font.pixelSize: 11
                font.weight: Font.Medium
                color: M3Theme.m3OnSurface
                elide: Text.ElideRight
                width: Math.min(implicitWidth, 90)
            }
            
            Text {
                text: widget.artist
                font.family: M3Theme.fontFamily
                font.pixelSize: 9
                color: M3Theme.m3OnSurfaceVariant
                elide: Text.ElideRight
                width: Math.min(implicitWidth, 90)
                visible: widget.artist !== ""
            }
        }

        // Separator
        Rectangle {
            width: 1
            height: 16
            radius: 0.5
            color: M3Theme.m3OutlineVariant
            anchors.verticalCenter: parent.verticalCenter
            opacity: 0.5
        }

        // Media controls row
        Row {
            spacing: 2
            anchors.verticalCenter: parent.verticalCenter

            // Previous button
            Rectangle {
                width: 22
                height: 22
                radius: 11
                color: prevMA.containsMouse && widget.canPrev ? M3Theme.m3SurfaceContainerHighest : "transparent"
                opacity: widget.canPrev ? 1 : 0.4

                Text {
                    anchors.centerIn: parent
                    text: "skip_previous"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 16
                    color: M3Theme.m3OnSurfaceVariant
                }

                MouseArea {
                    id: prevMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: widget.canPrev ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        if (widget.activePlayer && widget.canPrev)
                            widget.activePlayer.previous();
                    }
                }
            }

            // Play/pause button
            Rectangle {
                width: 26
                height: 26
                radius: 13
                color: playPauseMA.containsMouse ? M3Theme.m3Primary : M3Theme.m3PrimaryContainer

                Text {
                    anchors.centerIn: parent
                    text: widget.isPlaying ? "pause" : "play_arrow"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 16
                    color: playPauseMA.containsMouse ? M3Theme.m3OnPrimary : M3Theme.m3OnPrimaryContainer
                }

                MouseArea {
                    id: playPauseMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (widget.activePlayer)
                            widget.activePlayer.togglePlaying();
                    }
                }
            }

            // Next button
            Rectangle {
                width: 22
                height: 22
                radius: 11
                color: nextMA.containsMouse && widget.canNext ? M3Theme.m3SurfaceContainerHighest : "transparent"
                opacity: widget.canNext ? 1 : 0.4

                Text {
                    anchors.centerIn: parent
                    text: "skip_next"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 16
                    color: M3Theme.m3OnSurfaceVariant
                }

                MouseArea {
                    id: nextMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: widget.canNext ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        if (widget.activePlayer && widget.canNext)
                            widget.activePlayer.next();
                    }
                }
            }
        }
    }
}
