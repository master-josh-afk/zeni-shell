import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "../../../service" as Service

import "."
import "../../theme"
import "../../ui" as UI

// Control Center - Clean, polished design
UI.PanelPopupBase {
    id: dashboard

    popupWidth: 380
    popupHeight: 519 + (Service.MprisService.hasPlayer ? 84 : 0)

    // Weather data
    property var weatherData: Service.LocationService.data.weather
    property int weatherCode: weatherData && weatherData.current_weather ? weatherData.current_weather.weathercode : 0
    property real temperature: weatherData && weatherData.current_weather ? weatherData.current_weather.temperature : 0
    property bool isRaining: weatherCode >= 51 && weatherCode <= 82
    property bool isSnowing: weatherCode >= 71 && weatherCode <= 86
    property bool isThunder: weatherCode >= 95 && weatherCode <= 99
    property bool isCloudy: weatherCode >= 2 && weatherCode <= 48
    property bool isSunny: weatherCode <= 1

    onOpened: {
        Service.VolumeService.refresh();
        Service.WiFiService.scan();
        Service.BatteryService.refresh();
    }

    backgroundColor: M3Theme.m3SurfaceContainer
    contentMargins: 18

    content: Column {
        id: contentColumn
        anchors.fill: parent
        spacing: 12

        // ========================================
        // Weather Card with Animations
        // ========================================
        Rectangle {
            width: parent.width
            height: 100
            radius: 20
            clip: true
            
            // Dynamic gradient based on weather
            gradient: Gradient {
                GradientStop { 
                    position: 0.0
                    color: dashboard.isRaining ? "#1e3a5f" : 
                           dashboard.isSnowing ? "#3d4f61" :
                           dashboard.isThunder ? "#1a1f2e" :
                           dashboard.isCloudy ? "#3d4a5c" :
                           dashboard.isSunny ? "#f59e0b" : "#4a5c6a"
                }
                GradientStop { 
                    position: 1.0
                    color: dashboard.isRaining ? "#2563eb" : 
                           dashboard.isSnowing ? "#64748b" :
                           dashboard.isThunder ? "#475569" :
                           dashboard.isCloudy ? "#64748b" :
                           dashboard.isSunny ? "#ea580c" : "#64748b"
                }
            }

            // Rain animation
            Item {
                anchors.fill: parent
                visible: dashboard.isRaining
                clip: true

                Repeater {
                    model: 25
                    Rectangle {
                        width: 2
                        height: 10 + Math.random() * 8
                        radius: 1
                        color: Qt.rgba(1, 1, 1, 0.3 + Math.random() * 0.3)
                        x: Math.random() * parent.width
                        y: -20

                        SequentialAnimation on y {
                            loops: Animation.Infinite
                            PropertyAnimation {
                                from: -20
                                to: parent.height + 20
                                duration: 500 + Math.random() * 400
                            }
                        }
                    }
                }
            }

            // Snow animation
            Item {
                anchors.fill: parent
                visible: dashboard.isSnowing
                clip: true

                Repeater {
                    model: 20
                    Rectangle {
                        width: 4 + Math.random() * 3
                        height: width
                        radius: width / 2
                        color: Qt.rgba(1, 1, 1, 0.5 + Math.random() * 0.3)
                        x: Math.random() * parent.width

                        SequentialAnimation on y {
                            loops: Animation.Infinite
                            PropertyAnimation {
                                from: -10
                                to: parent.height + 10
                                duration: 2500 + Math.random() * 2000
                            }
                        }
                    }
                }
            }

            // Thunder flash
            Rectangle {
                anchors.fill: parent
                color: "white"
                opacity: 0
                visible: dashboard.isThunder

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    running: dashboard.isThunder
                    PauseAnimation { duration: 2500 + Math.random() * 3000 }
                    PropertyAnimation { to: 0.7; duration: 50 }
                    PropertyAnimation { to: 0; duration: 50 }
                    PropertyAnimation { to: 0.5; duration: 50 }
                    PropertyAnimation { to: 0; duration: 100 }
                }
            }

            // Sun glow animation
            Item {
                anchors.fill: parent
                visible: dashboard.isSunny
                opacity: 0.25

                Rectangle {
                    width: 120
                    height: 120
                    radius: 60
                    x: parent.width - 60
                    y: -30
                    color: "transparent"
                    border.width: 25
                    border.color: Qt.rgba(1, 1, 1, 0.4)
                    
                    SequentialAnimation on scale {
                        loops: Animation.Infinite
                        PropertyAnimation { to: 1.15; duration: 2000; easing.type: Easing.InOutSine }
                        PropertyAnimation { to: 1.0; duration: 2000; easing.type: Easing.InOutSine }
                    }
                }
            }

            // Weather content
            Item {
                anchors.fill: parent
                anchors.margins: 14

                // Left side: Weather icon + info
                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10

                    Text {
                        text: Service.LocationService.weatherSymbolFromCode(dashboard.weatherCode)
                        font.family: M3Theme.iconFont
                        font.pixelSize: 38
                        color: "white"
                        anchors.verticalCenter: parent.verticalCenter
                        
                        SequentialAnimation on scale {
                            loops: Animation.Infinite
                            PropertyAnimation { to: 1.05; duration: 1500; easing.type: Easing.InOutSine }
                            PropertyAnimation { to: 1.0; duration: 1500; easing.type: Easing.InOutSine }
                        }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1

                        Text {
                            text: Math.round(dashboard.temperature) + "°"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 32
                            font.weight: Font.Medium
                            color: "white"
                        }

                        Text {
                            text: Service.LocationService.weatherDescriptionFromCode(dashboard.weatherCode)
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            color: Qt.rgba(1, 1, 1, 0.85)
                        }

                        Text {
                            text: Service.LocationService.stableName || Service.SettingsService.locationName || ""
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 10
                            color: Qt.rgba(1, 1, 1, 0.6)
                            visible: text !== ""
                        }
                    }
                }

                // Right side: Time & Date
                Column {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1
                    
                    Text {
                        text: Service.TimeService.timeShort
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 28
                        font.weight: Font.Medium
                        color: "white"
                        anchors.right: parent.right
                    }

                    Text {
                        text: Service.TimeService.date
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 10
                        color: Qt.rgba(1, 1, 1, 0.75)
                        anchors.right: parent.right
                    }

                    Text {
                        text: Service.TimeService.greeting
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 10
                        color: Qt.rgba(1, 1, 1, 0.6)
                        anchors.right: parent.right
                    }
                }
            }
        }

        // ========================================
        // Quick Toggles - 2x3 Grid
        // ========================================
        Grid {
            width: parent.width
            columns: 3
            spacing: 10

            // WiFi Toggle
            ControlTile {
                width: (parent.width - 20) / 3
                height: 88
                icon: Service.WiFiService.wifiEnabled ? "wifi" : "wifi_off"
                label: "WiFi"
                sublabel: Service.WiFiService.wifiEnabled ? 
                    (Service.WiFiService.activeConnection || "On") : "Off"
                active: Service.WiFiService.wifiEnabled
                activeColor: M3Theme.m3Primary
                onClicked: Service.WiFiService.toggleWifi()
                onPressAndHold: {
                    dashboard.close();
                    Service.IpcService.openWifiPopup();
                }
            }

            // Bluetooth Toggle
            ControlTile {
                width: (parent.width - 20) / 3
                height: 88
                icon: "bluetooth"
                label: "Bluetooth"
                sublabel: Service.BluetoothService.enabled ? 
                    (Service.BluetoothService.connectedDevices.length > 0 ? 
                        Service.BluetoothService.connectedDevices[0].name : "On") : "Off"
                active: Service.BluetoothService.enabled
                activeColor: M3Theme.m3Secondary
                onClicked: Service.BluetoothService.toggleBluetooth()
                onPressAndHold: {
                    dashboard.close();
                    Service.IpcService.openBluetoothPopup();
                }
            }

            // Do Not Disturb Toggle
            ControlTile {
                width: (parent.width - 20) / 3
                height: 88
                icon: Service.SettingsService.doNotDisturb ? "do_not_disturb_on" : "notifications"
                label: "Focus"
                sublabel: Service.SettingsService.doNotDisturb ? "On" : "Off"
                active: Service.SettingsService.doNotDisturb
                activeColor: M3Theme.m3Tertiary
                onClicked: Service.SettingsService.setDoNotDisturb(!Service.SettingsService.doNotDisturb)
            }

            // Night Light Toggle
            ControlTile {
                width: (parent.width - 20) / 3
                height: 88
                icon: "nightlight"
                label: "Night Light"
                sublabel: Service.SettingsService.nightLightEnabled ? "On" : "Off"
                active: Service.SettingsService.nightLightEnabled
                activeColor: "#F59E0B"
                onClicked: Service.SettingsService.setNightLightEnabled(!Service.SettingsService.nightLightEnabled)
            }

            // Screen Recording Toggle
            ControlTile {
                width: (parent.width - 20) / 3
                height: 88
                icon: Service.ScreenRecorderService.isRecording ? "stop_circle" : "screen_record"
                label: "Record"
                sublabel: Service.ScreenRecorderService.isRecording ? "Recording" : "Off"
                active: Service.ScreenRecorderService.isRecording
                activeColor: M3Theme.m3Error
                onClicked: {
                    if (Service.ScreenRecorderService.isRecording) {
                        Service.ScreenRecorderService.stopRecording();
                    } else {
                        dashboard.close();
                        Service.IpcService.openScreenRecorder();
                    }
                }
            }

            // Theme Toggle
            ControlTile {
                width: (parent.width - 20) / 3
                height: 88
                icon: Service.SettingsService.useWallpaperColors ? "auto_awesome" : "palette"
                label: "Theme"
                sublabel: Service.SettingsService.useWallpaperColors ? "Dynamic" : (Service.SettingsService.predefinedScheme || "Custom")
                active: Service.SettingsService.useWallpaperColors
                activeColor: M3Theme.m3Primary
                onClicked: Service.ColorSchemeService.nextScheme()
                onPressAndHold: {
                    dashboard.close();
                    Service.IpcService.openSettings(3); // Theme section
                }
            }
        }

        // ========================================
        // Volume & Brightness Sliders
        // ========================================
        Rectangle {
            width: parent.width
            height: 124
            radius: 20
            color: M3Theme.m3SurfaceContainerHigh

            Column {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                // Volume Slider
                SliderRow {
                    width: parent.width
                    icon: Service.VolumeService.muted ? "volume_off" : 
                          Service.VolumeService.volume < 50 ? "volume_down" : "volume_up"
                    iconColor: Service.VolumeService.muted ? M3Theme.m3Error : M3Theme.m3Primary
                    value: Service.VolumeService.volume
                    accentColor: Service.VolumeService.muted ? M3Theme.m3Outline : M3Theme.m3Primary
                    onSliderMoved: (val) => Service.VolumeService.setVolume(val)
                    onIconClicked: Service.VolumeService.toggleMute()
                }

                // Brightness Slider
                SliderRow {
                    width: parent.width
                    icon: Service.BrightnessService.brightness > 50 ? "brightness_high" : "brightness_low"
                    iconColor: M3Theme.m3Secondary
                    value: Service.BrightnessService.brightness
                    accentColor: M3Theme.m3Secondary
                    onSliderMoved: (val) => Service.BrightnessService.setBrightness(Math.max(5, val))
                }
            }
        }

        // ========================================
        // Media Player (Compact)
        // ========================================
        Rectangle {
            width: parent.width
            height: Service.MprisService.hasPlayer ? 72 : 0
            radius: 20
            color: M3Theme.m3SurfaceContainerHigh
            visible: Service.MprisService.hasPlayer
            clip: true

            Behavior on height { 
                NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic } 
            }

            Row {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                // Album art
                Rectangle {
                    width: 48
                    height: 48
                    radius: 12
                    color: M3Theme.m3TertiaryContainer
                    clip: true
                    anchors.verticalCenter: parent.verticalCenter

                    Image {
                        id: albumArt
                        anchors.fill: parent
                        source: Service.MprisService.trackArtUrl || ""
                        fillMode: Image.PreserveAspectCrop
                        visible: status === Image.Ready
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "music_note"
                        font.family: M3Theme.iconFont
                        font.pixelSize: 22
                        color: M3Theme.m3OnTertiaryContainer
                        visible: albumArt.status !== Image.Ready
                    }
                }

                // Track info
                Column {
                    width: parent.width - 48 - 110 - 24
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        width: parent.width
                        text: Service.MprisService.trackTitle || "Nothing Playing"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        text: Service.MprisService.trackArtist || "Unknown"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                        elide: Text.ElideRight
                    }
                }

                // Controls
                Row {
                    spacing: 4
                    anchors.verticalCenter: parent.verticalCenter

                    MediaButton {
                        icon: "skip_previous"
                        size: 36
                        onClicked: Service.MprisService.previous()
                    }

                    MediaButton {
                        icon: Service.MprisService.isPlaying ? "pause" : "play_arrow"
                        size: 40
                        highlighted: true
                        onClicked: Service.MprisService.togglePlaying()
                    }

                    MediaButton {
                        icon: "skip_next"
                        size: 36
                        onClicked: Service.MprisService.next()
                    }
                }
            }
        }

        // ========================================
        // Bottom Actions
        // ========================================
        Row {
            width: parent.width
            spacing: 10

            // Settings
            ActionButton {
                width: parent.width - 110
                icon: "settings"
                label: "Settings"
                onClicked: {
                    dashboard.close();
                    Service.IpcService.openSettings(-1);
                }
            }

            // Lock
            ActionButton {
                width: 48
                icon: "lock"
                onClicked: lockProc.running = true
                Process { id: lockProc; command: ["loginctl", "lock-session"] }
            }

            // Power
            ActionButton {
                width: 48
                icon: "power_settings_new"
                danger: true
                onClicked: {
                    dashboard.close();
                    Service.IpcService.openPowerMenu();
                }
            }
        }
    }

    // ========================================
    // Control Tile Component
    // ========================================
    component ControlTile: Rectangle {
        id: tile
        
        property string icon: ""
        property string label: ""
        property string sublabel: ""
        property bool active: false
        property color activeColor: M3Theme.m3Primary
        
        signal clicked()
        signal pressAndHold()

        radius: 16
        color: active ? activeColor : M3Theme.m3SurfaceContainerHighest

        Behavior on color { ColorAnimation { duration: M3Theme.animNormal } }

        Column {
            anchors.centerIn: parent
            spacing: 6

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: tile.icon
                font.family: M3Theme.iconFont
                font.pixelSize: 24
                color: active ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                
                Behavior on color { ColorAnimation { duration: M3Theme.animNormal } }
            }

            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 1

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: tile.label
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: active ? M3Theme.m3OnPrimary : M3Theme.m3OnSurface
                    
                    Behavior on color { ColorAnimation { duration: M3Theme.animNormal } }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: tile.sublabel
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 10
                    color: active ? Qt.rgba(M3Theme.m3OnPrimary.r, M3Theme.m3OnPrimary.g, M3Theme.m3OnPrimary.b, 0.8) : M3Theme.m3OnSurfaceVariant
                    visible: tile.sublabel !== ""
                    
                    Behavior on color { ColorAnimation { duration: M3Theme.animNormal } }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.clicked()
            onPressAndHold: tile.pressAndHold()
        }

        // Hover effect
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: "white"
            opacity: tileMA.containsMouse ? 0.08 : 0
            
            Behavior on opacity { NumberAnimation { duration: M3Theme.animFast } }
            
            MouseArea {
                id: tileMA
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: tile.clicked()
                onPressAndHold: tile.pressAndHold()
            }
        }
    }

    // ========================================
    // Slider Row Component - iOS style
    // ========================================
    component SliderRow: Item {
        id: sliderRow
        height: 44
        
        property string icon: ""
        property color iconColor: M3Theme.m3Primary
        property real value: 0
        property color accentColor: M3Theme.m3Primary
        
        signal sliderMoved(real newValue)
        signal iconClicked()

        // Local value for smooth dragging
        property real localValue: value
        property bool isDragging: false

        // Sync local value when not dragging
        onValueChanged: {
            if (!isDragging) {
                localValue = value;
            }
        }

        Row {
            anchors.fill: parent
            spacing: 12

            // Icon button
            Rectangle {
                width: 40
                height: 40
                radius: 12
                color: Qt.rgba(sliderRow.iconColor.r, sliderRow.iconColor.g, sliderRow.iconColor.b, 0.15)
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.centerIn: parent
                    text: sliderRow.icon
                    font.family: M3Theme.iconFont
                    font.pixelSize: 20
                    color: sliderRow.iconColor
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sliderRow.iconClicked()
                }
            }

            // Slider track - iOS style (no handle, expands on drag)
            Item {
                id: sliderTrack
                width: parent.width - 40 - 48 - 24
                height: 44
                anchors.verticalCenter: parent.verticalCenter

                // Track background
                Rectangle {
                    id: trackBg
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    height: sliderRow.isDragging ? 14 : 8
                    radius: height / 2
                    color: M3Theme.m3SurfaceContainerHighest

                    Behavior on height { 
                        NumberAnimation { duration: 150; easing.type: Easing.OutCubic } 
                    }

                    // Active fill
                    Rectangle {
                        width: Math.max(height, parent.width * (sliderRow.localValue / 100))
                        height: parent.height
                        radius: parent.radius
                        color: sliderRow.accentColor
                    }
                }

                MouseArea {
                    id: trackMA
                    anchors.fill: parent
                    anchors.topMargin: -8
                    anchors.bottomMargin: -8
                    cursorShape: Qt.PointingHandCursor
                    
                    onPressed: function(mouse) { 
                        sliderRow.isDragging = true;
                        var newVal = Math.max(0, Math.min(100, Math.round((mouse.x / sliderTrack.width) * 100)));
                        sliderRow.localValue = newVal;
                        sliderRow.sliderMoved(newVal); 
                    }
                    onPositionChanged: function(mouse) { 
                        if (pressed) {
                            var newVal = Math.max(0, Math.min(100, Math.round((mouse.x / sliderTrack.width) * 100)));
                            sliderRow.localValue = newVal;
                            sliderRow.sliderMoved(newVal); 
                        }
                    }
                    onReleased: {
                        sliderRow.isDragging = false;
                    }
                    onCanceled: {
                        sliderRow.isDragging = false;
                    }
                }
            }

            // Value text
            Text {
                text: Math.round(sliderRow.localValue) + "%"
                font.family: M3Theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.Medium
                color: M3Theme.m3OnSurfaceVariant
                width: 44
                horizontalAlignment: Text.AlignRight
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    // ========================================
    // Media Button Component
    // ========================================
    component MediaButton: Rectangle {
        id: mediaBtn
        
        property string icon: ""
        property int size: 36
        property bool highlighted: false
        
        signal clicked()

        width: size
        height: size
        radius: size / 2
        color: highlighted ? M3Theme.m3Primary : "transparent"

        Text {
            anchors.centerIn: parent
            text: mediaBtn.icon
            font.family: M3Theme.iconFont
            font.pixelSize: highlighted ? 20 : 18
            color: highlighted ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            hoverEnabled: true
            onClicked: mediaBtn.clicked()
        }

        // Hover effect for non-highlighted
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: M3Theme.m3OnSurface
            opacity: mediaBtnMA.containsMouse && !highlighted ? 0.08 : 0
            visible: !highlighted
            
            MouseArea {
                id: mediaBtnMA
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: mediaBtn.clicked()
            }
        }
    }

    // ========================================
    // Action Button Component
    // ========================================
    component ActionButton: Rectangle {
        id: actionBtn
        
        property string icon: ""
        property string label: ""
        property bool danger: false
        
        signal clicked()

        height: 48
        radius: 14
        color: actionBtnMA.containsMouse ? 
            (danger ? M3Theme.m3ErrorContainer : M3Theme.m3SurfaceContainerHighest) : 
            M3Theme.m3SurfaceContainerHigh

        Behavior on color { ColorAnimation { duration: M3Theme.animFast } }

        Row {
            anchors.centerIn: parent
            spacing: label !== "" ? 8 : 0

            Text {
                text: actionBtn.icon
                font.family: M3Theme.iconFont
                font.pixelSize: 20
                color: danger ? 
                    (actionBtnMA.containsMouse ? M3Theme.m3OnErrorContainer : M3Theme.m3Error) : 
                    M3Theme.m3OnSurfaceVariant
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                visible: actionBtn.label !== ""
                text: actionBtn.label
                font.family: M3Theme.fontFamily
                font.pixelSize: 14
                font.weight: Font.Medium
                color: M3Theme.m3OnSurface
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        MouseArea {
            id: actionBtnMA
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: actionBtn.clicked()
        }
    }
}
