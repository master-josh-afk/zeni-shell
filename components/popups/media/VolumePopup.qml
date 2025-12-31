import QtQuick
import QtQuick.Layouts
import "../../../service" as Service
import "../../theme"
import "../../ui" as UI

// Material 3 Volume Popup - Modern redesign
UI.PanelPopupBase {
    id: volumePopup

    popupWidth: 300
    popupHeight: 355

    onOpened: Service.VolumeService.refresh()

    content: Column {
        anchors.fill: parent
        spacing: 16

        // Header with large volume display
        Rectangle {
            width: parent.width
            height: 80
            radius: 16
            color: M3Theme.m3PrimaryContainer

            Row {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 16

                // Large volume icon with mute toggle
                Rectangle {
                    width: 48
                    height: 48
                    radius: 24
                    color: volumeIconMA.containsMouse ? Qt.rgba(0,0,0,0.1) : "transparent"
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        anchors.centerIn: parent
                        text: Service.VolumeService.muted ? "volume_off" : 
                              Service.VolumeService.volume === 0 ? "volume_mute" :
                              Service.VolumeService.volume < 50 ? "volume_down" : "volume_up"
                        font.family: M3Theme.iconFont
                        font.pixelSize: 32
                        color: Service.VolumeService.muted ? M3Theme.m3Error : M3Theme.m3OnPrimaryContainer
                    }

                    MouseArea {
                        id: volumeIconMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Service.VolumeService.toggleMute()
                    }
                }

                // Volume percentage display
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: Service.VolumeService.muted ? "Muted" : Service.VolumeService.volume + "%"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 28
                        font.weight: Font.Medium
                        color: M3Theme.m3OnPrimaryContainer
                    }

                    Text {
                        text: "Speaker Volume"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnPrimaryContainer
                        opacity: 0.7
                    }
                }

                Item { Layout.fillWidth: true; width: 10 }

                // Settings button
                Rectangle {
                    width: 36
                    height: 36
                    radius: 18
                    color: settingsMA.containsMouse ? Qt.rgba(0,0,0,0.1) : "transparent"
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        anchors.centerIn: parent
                        text: "tune"
                        font.family: M3Theme.iconFont
                        font.pixelSize: 20
                        color: M3Theme.m3OnPrimaryContainer
                    }

                    MouseArea {
                        id: settingsMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Qt.openUrlExternally("pavucontrol")
                    }
                }
            }
        }

        // Output Volume Slider
        Column {
            width: parent.width
            spacing: 10

            Row {
                width: parent.width
                spacing: 8

                Text {
                    text: "speaker"
                    font.family: M3Theme.iconFont
                    font.pixelSize: 18
                    color: M3Theme.m3OnSurfaceVariant
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: "Output"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurface
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            // iOS-style volume slider
            IOSSlider {
                width: parent.width
                value: Service.VolumeService.volume
                accentColor: Service.VolumeService.muted ? M3Theme.m3Outline : M3Theme.m3Primary
                onSliderMoved: (val) => Service.VolumeService.setVolume(val)
            }

            // Quick volume presets
            Row {
                width: parent.width
                spacing: 8

                Repeater {
                    model: [0, 25, 50, 75, 100]

                    Rectangle {
                        width: (parent.width - 32) / 5
                        height: 28
                        radius: 14
                        color: Service.VolumeService.volume === modelData ? M3Theme.m3SecondaryContainer : 
                               presetMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : M3Theme.m3SurfaceContainerHighest

                        Text {
                            anchors.centerIn: parent
                            text: modelData + "%"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            font.weight: Service.VolumeService.volume === modelData ? Font.Medium : Font.Normal
                            color: Service.VolumeService.volume === modelData ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant
                        }

                        MouseArea {
                            id: presetMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Service.VolumeService.setVolume(modelData)
                        }

                        Behavior on color { ColorAnimation { duration: 150 } }
                    }
                }
            }
        }

        UI.Divider { width: parent.width }

        // Microphone Section
        Column {
            width: parent.width
            spacing: 10

            Row {
                width: parent.width
                spacing: 8

                Rectangle {
                    width: 32
                    height: 32
                    radius: 16
                    color: micToggleMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: Service.VolumeService.micMuted ? "mic_off" : "mic"
                        font.family: M3Theme.iconFont
                        font.pixelSize: 18
                        color: Service.VolumeService.micMuted ? M3Theme.m3Error : M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: micToggleMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Service.VolumeService.toggleMicMute()
                    }
                }

                Text {
                    text: "Microphone"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurface
                    anchors.verticalCenter: parent.verticalCenter
                }

                Item { width: 10; height: 1; Layout.fillWidth: true }

                Text {
                    text: Service.VolumeService.micMuted ? "Muted" : Service.VolumeService.micVolume + "%"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 12
                    color: Service.VolumeService.micMuted ? M3Theme.m3Error : M3Theme.m3OnSurfaceVariant
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            // iOS-style mic slider
            IOSSlider {
                width: parent.width
                value: Service.VolumeService.micVolume
                accentColor: Service.VolumeService.micMuted ? M3Theme.m3Outline : M3Theme.m3Tertiary
                onSliderMoved: (val) => Service.VolumeService.setMicVolume(val)
            }
        }
    }

    // ========================================
    // iOS-style Slider Component
    // ========================================
    component IOSSlider: Item {
        id: iosSlider
        height: 44
        
        property real value: 0
        property color accentColor: M3Theme.m3Primary
        
        signal sliderMoved(real newValue)

        // Local value for smooth dragging
        property real localValue: value
        property bool isDragging: false

        onValueChanged: {
            if (!isDragging) {
                localValue = value;
            }
        }

        // Track background
        Rectangle {
            id: trackBg
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: iosSlider.isDragging ? 14 : 8
            radius: height / 2
            color: M3Theme.m3SurfaceContainerHighest

            Behavior on height { 
                NumberAnimation { duration: 150; easing.type: Easing.OutCubic } 
            }

            // Active fill
            Rectangle {
                width: Math.max(height, parent.width * (iosSlider.localValue / 100))
                height: parent.height
                radius: parent.radius
                color: iosSlider.accentColor
            }
        }

        MouseArea {
            id: trackMA
            anchors.fill: parent
            anchors.topMargin: -8
            anchors.bottomMargin: -8
            cursorShape: Qt.PointingHandCursor
            
            onPressed: function(mouse) { 
                iosSlider.isDragging = true;
                var newVal = Math.max(0, Math.min(100, Math.round((mouse.x / iosSlider.width) * 100)));
                iosSlider.localValue = newVal;
                iosSlider.sliderMoved(newVal); 
            }
            onPositionChanged: function(mouse) { 
                if (pressed) {
                    var newVal = Math.max(0, Math.min(100, Math.round((mouse.x / iosSlider.width) * 100)));
                    iosSlider.localValue = newVal;
                    iosSlider.sliderMoved(newVal); 
                }
            }
            onReleased: {
                iosSlider.isDragging = false;
            }
            onCanceled: {
                iosSlider.isDragging = false;
            }
        }
    }
}
