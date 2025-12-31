import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Qt5Compat.GraphicalEffects

import "."
import "../theme"
import "../popups"
import "../../service" as Service
import "tabs" as Tabs

// Material 3 Settings Window
PanelWindow {
    id: settingsWindow

    property bool isOpen: false
    required property var screen
    property int currentSection: 0
    property bool editingProfile: false

    // Profile icons
    property var profileIcons: ["person", "face", "sentiment_satisfied", "mood", "face_2", "face_3", "face_4", "face_5", "face_6", "psychology", "self_improvement", "sports_esports", "headphones", "code", "terminal", "computer", "rocket_launch", "pets", "eco", "star"]

    visible: isOpen

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    Shortcut {
        sequence: "Escape"
        onActivated: {
            if (editingProfile) {
                editingProfile = false;
            } else {
                settingsWindow.isOpen = false;
            }
        }
    }

    // IPC Signal Connections
    Connections {
        target: Service.IpcService

        function onOpenSettings(section) {
            if (section >= 0 && section <= 5) {
                settingsWindow.currentSection = section;
            }
            settingsWindow.isOpen = true;
        }

        function onCloseSettings() {
            settingsWindow.isOpen = false;
        }

        function onToggleSettings() {
            settingsWindow.isOpen = !settingsWindow.isOpen;
        }

        function onOpenWallpaperPicker() {
            settingsWindow.currentSection = 2;
            settingsWindow.isOpen = true;
            Qt.callLater(function () {
                wallpaperPicker.open();
            });
        }
    }

    // Dim background
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: settingsWindow.isOpen ? 0.65 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: settingsWindow.isOpen = false
        }
    }

    // Main Container
    Rectangle {
        id: container
        anchors.centerIn: parent
        width: Math.min(parent.width - 80, 920)
        height: Math.min(parent.height - 60, 640)
        color: M3Theme.m3Surface
        radius: 28

        scale: settingsWindow.isOpen ? 1 : 0.92
        opacity: settingsWindow.isOpen ? 1 : 0

        Behavior on scale {
            NumberAnimation {
                duration: M3Theme.animVerySlow
                easing.type: Easing.OutBack
                easing.overshoot: 1.2
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }

        // Subtle border
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            radius: parent.radius
            border.color: M3Theme.m3OutlineVariant
            border.width: 1
            opacity: 0.5
        }

        RowLayout {
            anchors.fill: parent
            spacing: 0

            // ========================================
            // Left Navigation Rail
            // ========================================
            Rectangle {
                Layout.preferredWidth: 240
                Layout.fillHeight: true
                color: M3Theme.m3SurfaceContainer
                radius: 28

                // Cover right radius
                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 28
                    color: parent.color
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 8

                    // Header
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.bottomMargin: 8
                        spacing: 12

                        // Rectangle {
                        //     Layout.preferredWidth: 40
                        //     Layout.preferredHeight: 40
                        //     Layout.alignment: Qt.AlignVCenter
                        //     radius: 12
                        //     color: M3Theme.m3PrimaryContainer

                        //     Text {
                        //         anchors.centerIn: parent
                        //         text: "settings"
                        //         font.family: "Material Symbols Outlined"
                        //         font.pixelSize: 22
                        //         color: M3Theme.m3OnPrimaryContainer
                        //     }
                        // }

                        Text {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            text: "Settings"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 20
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurface
                        }
                    }

                    // Divider
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.leftMargin: 4
                        Layout.rightMargin: 4
                        height: 1
                        color: M3Theme.m3OutlineVariant
                        opacity: 0.5
                    }

                    // Scrollable Navigation Items
                    Flickable {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        contentHeight: navColumn.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                            contentItem: Rectangle {
                                implicitWidth: 4
                                radius: 2
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: 0.4
                            }
                        }

                        ColumnLayout {
                            id: navColumn
                            width: parent.width
                            spacing: 8

                            Repeater {
                                model: [
                                    {
                                        icon: "account_circle",
                                        label: "Profile",
                                        desc: "Your identity"
                                    },
                                    {
                                        icon: "palette",
                                        label: "Appearance",
                                        desc: "Colors & themes"
                                    },
                                    {
                                        icon: "dock_to_bottom",
                                        label: "Bar",
                                        desc: "Panel style"
                                    },
                                    {
                                        icon: "wallpaper",
                                        label: "Wallpaper",
                                        desc: "Background"
                                    },
                                    {
                                        icon: "volume_up",
                                        label: "Sound",
                                        desc: "Volume & audio"
                                    },
                                    {
                                        icon: "location_on",
                                        label: "Location",
                                        desc: "Weather & Region"
                                    },
                                    {
                                        icon: "wifi",
                                        label: "Network",
                                        desc: "Connectivity"
                                    },
                                    {
                                        icon: "desktop_windows",
                                        label: "Display",
                                        desc: "Monitors & screens"
                                    },
                                    {
                                        icon: "apps",
                                        label: "Apps",
                                        desc: "Web apps & browser"
                                    },
                                    {
                                        icon: "info",
                                        label: "About",
                                        desc: "System info"
                                    }
                                ]

                                delegate: Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 52
                                    radius: 16

                                    property bool isSelected: settingsWindow.currentSection === index
                                    property bool isHovered: navMA.containsMouse

                                    color: isSelected ? M3Theme.m3PrimaryContainer : (isHovered ? M3Theme.m3SurfaceContainerHigh : "transparent")

                                    Behavior on color {
                                        ColorAnimation {
                                            duration: M3Theme.animNormal
                                        }
                                    }

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 12

                                        Rectangle {
                                            Layout.preferredWidth: 36
                                            Layout.preferredHeight: 36
                                            Layout.alignment: Qt.AlignVCenter
                                            radius: 10
                                            color: isSelected ? M3Theme.m3Primary : "transparent"

                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData.icon
                                                font.family: "Material Symbols Outlined"
                                                font.pixelSize: 20
                                                color: isSelected ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.alignment: Qt.AlignVCenter
                                            spacing: 1

                                            Text {
                                                Layout.fillWidth: true
                                                text: modelData.label
                                                font.family: M3Theme.fontFamily
                                                font.pixelSize: 14
                                                font.weight: isSelected ? Font.Medium : Font.Normal
                                                color: isSelected ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurface
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                Layout.fillWidth: true
                                                text: modelData.desc
                                                font.family: M3Theme.fontFamily
                                                font.pixelSize: 11
                                                color: isSelected ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                                                opacity: isSelected ? 0.8 : 0.6
                                                elide: Text.ElideRight
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: navMA
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: settingsWindow.currentSection = index
                                    }
                                }
                            }
                        }
                    }

                    // Theme Quick Toggle
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 48
                        radius: 14
                        color: M3Theme.m3SurfaceContainerHigh

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 10

                            Item {
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24
                                Layout.alignment: Qt.AlignVCenter

                                Text {
                                    anchors.centerIn: parent
                                    text: "auto_awesome"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 20
                                    color: M3Theme.isDynamic ? M3Theme.m3Primary : M3Theme.m3OnSurfaceVariant
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                                text: M3Theme.getThemeDisplayName()
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 13
                                color: M3Theme.m3OnSurface
                                elide: Text.ElideRight
                            }

                            Item {
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                                Layout.alignment: Qt.AlignVCenter

                                Text {
                                    anchors.centerIn: parent
                                    text: "chevron_right"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 18
                                    color: M3Theme.m3OnSurfaceVariant
                                    opacity: 0.6
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: settingsWindow.currentSection = 0
                        }
                    }
                }
            }

            // ========================================
            // Content Area
            // ========================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "transparent"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 0

                    // Header
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.bottomMargin: 20
                        spacing: 16

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            Text {
                                text: ["Profile", "Appearance", "Bar", "Wallpaper", "Sound", "Location", "Network", "Display", "Apps", "About"][settingsWindow.currentSection]
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 26
                                font.weight: Font.Medium
                                color: M3Theme.m3OnSurface
                            }

                            Text {
                                text: ["Your identity and avatar", "Customize colors and themes", "Configure panel settings", "Choose your background", "Adjust volume and audio", "Set your location for weather", "Manage connections", "Monitors & brightness", "Web apps & browser", "System information"][settingsWindow.currentSection]
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 13
                                color: M3Theme.m3OnSurfaceVariant
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                        }
                        // Close button
                        // Rectangle {
                        //     width: 40
                        //     height: 40
                        //     radius: 20
                        //     color: closeMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                        //     Text {
                        //         anchors.centerIn: parent
                        //         text: "close"
                        //         font.family: "Material Symbols Outlined"
                        //         font.pixelSize: 22
                        //         color: M3Theme.m3OnSurfaceVariant
                        //     }

                        //     MouseArea {
                        //         id: closeMA
                        //         anchors.fill: parent
                        //         hoverEnabled: true
                        //         cursorShape: Qt.PointingHandCursor
                        //         onClicked: settingsWindow.isOpen = false
                        //     }
                        // }
                    }

                    // Scrollable Content
                    Flickable {
                        id: contentFlickable
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        contentHeight: contentLoader.item ? contentLoader.item.implicitHeight : 0
                        clip: true
                        boundsBehavior: Flickable.DragAndOvershootBounds
                        flickDeceleration: 3000
                        maximumFlickVelocity: 4000
                        pixelAligned: true

                        // Smooth wheel scrolling using flick physics
                        WheelHandler {
                            id: wheelHandler
                            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                            onWheel: function (event) {
                                // Use larger multiplier for smoother, faster scrolling
                                let delta = event.angleDelta.y * 2.5;
                                // Flick instead of direct contentY manipulation for smooth physics
                                if (Math.abs(delta) > 0) {
                                    contentFlickable.flick(0, delta * 8);
                                }
                            }
                        }

                        ScrollBar.vertical: ScrollBar {
                            id: verticalScrollBar
                            policy: ScrollBar.AsNeeded
                            interactive: true
                            contentItem: Rectangle {
                                implicitWidth: 6
                                radius: 3
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: verticalScrollBar.active ? 0.6 : 0.3

                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: M3Theme.animNormal
                                    }
                                }
                            }
                        }

                        Loader {
                            id: contentLoader
                            width: contentFlickable.width - 16
                            sourceComponent: {
                                switch (settingsWindow.currentSection) {
                                case 0:
                                    return profileContent;
                                case 1:
                                    return appearanceContent;
                                case 2:
                                    return barContent;
                                case 3:
                                    return wallpaperContent;
                                case 4:
                                    return soundContent;
                                case 5:
                                    return locationContent;
                                case 6:
                                    return networkContent;
                                case 7:
                                    return displayContent;
                                case 8:
                                    return appsContent;
                                case 9:
                                    return aboutContent;
                                default:
                                    return profileContent;
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ========================================
    // Profile Edit Overlay
    // ========================================
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: settingsWindow.editingProfile ? 0.7 : 0
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animMedium
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: settingsWindow.editingProfile = false
        }
    }

    Rectangle {
        id: profileEditor
        anchors.centerIn: parent
        width: 360
        height: 420
        radius: 28
        color: M3Theme.m3SurfaceContainer
        visible: settingsWindow.editingProfile

        scale: settingsWindow.editingProfile ? 1 : 0.9
        opacity: settingsWindow.editingProfile ? 1 : 0

        Behavior on scale {
            NumberAnimation {
                duration: M3Theme.animSlow
                easing.type: Easing.OutBack
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animMedium
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 20

            // Header
            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "Edit Profile"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 20
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurface
                    Layout.fillWidth: true
                }

                Rectangle {
                    width: 36
                    height: 36
                    radius: 18
                    color: profileCloseMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: profileCloseMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: settingsWindow.editingProfile = false
                    }
                }
            }

            // Name Input
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Display Name"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurfaceVariant
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 48
                    radius: 12
                    color: M3Theme.m3SurfaceContainerHigh
                    border.color: nameInput.activeFocus ? M3Theme.m3Primary : "transparent"
                    border.width: 2

                    TextInput {
                        id: nameInput
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        verticalAlignment: Text.AlignVCenter
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 15
                        color: M3Theme.m3OnSurface
                        text: Service.SettingsService.userName || Quickshell.env("USER") || ""
                        selectByMouse: true
                        onTextChanged: Service.SettingsService.setUserName(text)
                    }
                }
            }

            // Icon Selection
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8

                Text {
                    text: "Choose Icon"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurfaceVariant
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 16
                    color: M3Theme.m3SurfaceContainerHigh
                    clip: true

                    GridView {
                        id: iconGrid
                        anchors.fill: parent
                        anchors.margins: 12
                        cellWidth: 52
                        cellHeight: 52
                        model: settingsWindow.profileIcons

                        delegate: Rectangle {
                            width: 48
                            height: 48
                            radius: 14
                            color: Service.SettingsService.userIcon === modelData ? M3Theme.m3PrimaryContainer : (iconItemMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent")

                            Text {
                                anchors.centerIn: parent
                                text: modelData
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 24
                                color: Service.SettingsService.userIcon === modelData ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                            }

                            MouseArea {
                                id: iconItemMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Service.SettingsService.setUserIcon(modelData);
                                    Service.SettingsService.setUserIconType("icon");
                                }
                            }
                        }
                    }
                }
            }

            // Done Button
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                radius: 22
                color: M3Theme.m3Primary

                Text {
                    anchors.centerIn: parent
                    text: "Done"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.Medium
                    color: M3Theme.m3OnPrimary
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: settingsWindow.editingProfile = false
                }
            }
        }
    }

    // ========================================
    // PROFILE SECTION
    // ========================================
    Component {
        id: profileContent

        Tabs.ProfileTab {
            screen: settingsWindow.screen
        }
    }

    // ========================================
    // APPEARANCE SECTION
    // ========================================
    Component {
        id: appearanceContent

        Tabs.AppearanceTab {}
    }

    // ========================================
    // BAR SECTION
    // ========================================
    Component {
        id: barContent

        BarSettingsPanel {}
    }

    // ========================================
    // WALLPAPER SECTION
    // ========================================
    Component {
        id: wallpaperContent

        ColumnLayout {
            spacing: 16

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 220
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh
                clip: true

                Image {
                    anchors.fill: parent
                    anchors.margins: 4
                    source: Service.WallpaperService.wallpaperPath ? "file://" + Service.WallpaperService.wallpaperPath : ""
                    fillMode: Image.PreserveAspectCrop
                    visible: Service.WallpaperService.wallpaperPath !== ""

                    layer.enabled: true
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: 16
                    color: M3Theme.m3SurfaceContainerHighest
                    visible: Service.WallpaperService.wallpaperPath === ""

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 12

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "wallpaper"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 48
                            color: M3Theme.m3OnSurfaceVariant
                            opacity: 0.4
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "No wallpaper set"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            color: M3Theme.m3OnSurfaceVariant
                        }
                    }
                }

                // Overlay button
                Rectangle {
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: 16
                    width: 48
                    height: 48
                    radius: 24
                    color: M3Theme.m3Primary

                    Text {
                        anchors.centerIn: parent
                        text: "add_photo_alternate"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: M3Theme.m3OnPrimary
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: wallpaperPicker.open()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: wallpaperActionsColumn.implicitHeight + 32
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh

                ColumnLayout {
                    id: wallpaperActionsColumn
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 4

                    Text {
                        text: "OPTIONS"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        font.letterSpacing: 1
                        color: M3Theme.m3Primary
                        Layout.bottomMargin: 8
                    }

                    SettingsItem {
                        label: "Choose Wallpaper"
                        description: Service.WallpaperService.wallpaperPath ? Service.WallpaperService.wallpaperPath.split("/").pop() : "Browse for images"
                        icon: "folder_open"
                        onClicked: wallpaperPicker.open()
                    }

                    SettingsItem {
                        label: "Clear Wallpaper"
                        description: "Remove current background"
                        icon: "delete"
                        visible: Service.WallpaperService.wallpaperPath !== ""
                        onClicked: Service.WallpaperService.clearWallpaper()
                    }

                    SettingsToggle {
                        label: "Overview Background"
                        description: "Show blurred wallpaper in Niri overview"
                        icon: "blur_on"
                        checked: Service.SettingsService.wallpaperOverviewEnabled
                        visible: Service.CompositorService.isNiri
                        onToggled: Service.SettingsService.setWallpaperOverviewEnabled(!Service.SettingsService.wallpaperOverviewEnabled)
                    }
                }
            }

            // Wallpaper Folder Section
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: wallpaperFolderColumn.implicitHeight + 32
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh

                ColumnLayout {
                    id: wallpaperFolderColumn
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    // Section Header
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Rectangle {
                            width: 36
                            height: 36
                            radius: 10
                            color: M3Theme.m3SecondaryContainer

                            Text {
                                anchors.centerIn: parent
                                text: "folder_special"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 20
                                color: M3Theme.m3OnSecondaryContainer
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: "Wallpaper Folder"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 16
                                font.weight: Font.Medium
                                color: M3Theme.m3OnSurface
                            }

                            Text {
                                text: "Set the folder to browse wallpapers from"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 12
                                color: M3Theme.m3OnSurfaceVariant
                            }
                        }
                    }

                    // Path Input
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 52
                        radius: 14
                        color: M3Theme.m3SurfaceContainerHighest
                        border.color: wallpaperPathInput.activeFocus ? M3Theme.m3Primary : M3Theme.m3OutlineVariant
                        border.width: wallpaperPathInput.activeFocus ? 2 : 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 8
                            spacing: 8

                            Text {
                                text: "folder"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 22
                                color: M3Theme.m3OnSurfaceVariant
                            }

                            TextInput {
                                id: wallpaperPathInput
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                verticalAlignment: Text.AlignVCenter
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 14
                                color: M3Theme.m3OnSurface
                                text: Service.SettingsService.wallpaperPath || ""
                                selectByMouse: true
                                clip: true

                                Text {
                                    anchors.fill: parent
                                    anchors.leftMargin: 0
                                    verticalAlignment: Text.AlignVCenter
                                    text: "~/Pictures/Wallpapers"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 14
                                    color: M3Theme.m3OnSurfaceVariant
                                    opacity: 0.5
                                    visible: wallpaperPathInput.text === "" && !wallpaperPathInput.activeFocus
                                }
                            }

                            // Save button
                            Rectangle {
                                Layout.preferredWidth: 36
                                Layout.preferredHeight: 36
                                radius: 18
                                color: savePathMA.containsMouse ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainerHigh
                                visible: wallpaperPathInput.text !== Service.SettingsService.wallpaperPath

                                Behavior on color {
                                    ColorAnimation {
                                        duration: M3Theme.animNormal
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: "check"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 20
                                    color: M3Theme.m3Primary
                                }

                                MouseArea {
                                    id: savePathMA
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        Service.SettingsService.setWallpaperPath(wallpaperPathInput.text);
                                    }
                                }
                            }
                        }
                    }

                    // Helper text
                    Text {
                        Layout.fillWidth: true
                        text: Service.SettingsService.wallpaperPath ? "✓ Wallpaper gallery will show images from this folder" : "Default: ~/Pictures/Wallpapers"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        color: Service.SettingsService.wallpaperPath ? M3Theme.m3Primary : M3Theme.m3OnSurfaceVariant
                        opacity: Service.SettingsService.wallpaperPath ? 1 : 0.7
                    }
                }
            }
        }
    }

    // ========================================
    // SOUND SECTION
    // ========================================
    Component {
        id: soundContent

        ColumnLayout {
            spacing: 16

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: outputColumn.implicitHeight + 32
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh

                ColumnLayout {
                    id: outputColumn
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 4

                    Text {
                        text: "OUTPUT"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        font.letterSpacing: 1
                        color: M3Theme.m3Primary
                        Layout.bottomMargin: 8
                    }

                    SettingsSlider {
                        label: "Volume"
                        icon: Service.VolumeService.muted ? "volume_off" : "volume_up"
                        value: Service.VolumeService.volume
                        suffix: "%"
                        onMoved: function (val) {
                            Service.VolumeService.setVolume(val);
                        }
                    }

                    SettingsToggle {
                        label: "Mute"
                        description: "Silence all audio"
                        icon: "volume_off"
                        checked: Service.VolumeService.muted
                        onToggled: Service.VolumeService.toggleMute()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: inputColumn.implicitHeight + 32
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh

                ColumnLayout {
                    id: inputColumn
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 4

                    Text {
                        text: "INPUT"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        font.letterSpacing: 1
                        color: M3Theme.m3Primary
                        Layout.bottomMargin: 8
                    }

                    SettingsItem {
                        label: "Microphone"
                        description: Service.VolumeService.micMuted ? "Muted" : "Active"
                        icon: Service.VolumeService.micMuted ? "mic_off" : "mic"
                        showChevron: false
                        onClicked: Service.VolumeService.toggleMicMute()
                    }
                }
            }
        }
    }

    // ========================================
    // NETWORK SECTION
    // ========================================
    Component {
        id: networkContent

        ColumnLayout {
            spacing: 16

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: wifiColumn.implicitHeight + 32
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh

                ColumnLayout {
                    id: wifiColumn
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 4

                    Text {
                        text: "WI-FI"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        font.letterSpacing: 1
                        color: M3Theme.m3Primary
                        Layout.bottomMargin: 8
                    }

                    SettingsToggle {
                        label: "Wi-Fi"
                        description: Service.WiFiService.wifiEnabled ? (Service.WiFiService.activeConnection || "Enabled") : "Disabled"
                        icon: Service.WiFiService.wifiEnabled ? "wifi" : "wifi_off"
                        checked: Service.WiFiService.wifiEnabled
                        onToggled: Service.WiFiService.toggleWifi()
                    }

                    SettingsItem {
                        label: "Connected Network"
                        description: Service.WiFiService.activeConnection || "Not connected"
                        icon: "lan"
                        showChevron: false
                    }
                }
            }
        }
    }

    // ========================================
    // DISPLAY SECTION - Monitors & Screens
    // ========================================
    Component {
        id: displayContent

        Tabs.DisplayTab {}
    }

    // ========================================
    // APPS SECTION - Web Apps & Browser
    // ========================================
    Component {
        id: appsContent

        Tabs.AppsTab {}
    }

    // ========================================
    // ABOUT SECTION - Zenith Shell
    // ========================================
    Component {
        id: aboutContent

        ColumnLayout {
            spacing: 20

            // Hero Card with Zenith Branding
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 200
                radius: 28
                color: M3Theme.m3SurfaceContainer

                // Gradient overlay
                Rectangle {
                    anchors.fill: parent
                    radius: 28
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop {
                            position: 0.0
                            color: Qt.rgba(M3Theme.m3Primary.r, M3Theme.m3Primary.g, M3Theme.m3Primary.b, 0.15)
                        }
                        GradientStop {
                            position: 1.0
                            color: Qt.rgba(M3Theme.m3Tertiary.r, M3Theme.m3Tertiary.g, M3Theme.m3Tertiary.b, 0.1)
                        }
                    }
                }

                // Decorative code lines background
                Item {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: parent.width * 0.4
                    clip: true
                    opacity: 0.08

                    Column {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.rightMargin: 20
                        spacing: 10
                        Repeater {
                            model: 6
                            Rectangle {
                                anchors.right: parent.right
                                width: 40 + Math.random() * 120
                                height: 2
                                radius: 1
                                color: M3Theme.m3OnSurface
                            }
                        }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 28
                    spacing: 28

                    // Logo
                    Rectangle {
                        width: 100
                        height: 100
                        radius: 28
                        color: M3Theme.m3PrimaryContainer

                        Text {
                            anchors.centerIn: parent
                            text: "terminal"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 52
                            color: M3Theme.m3OnPrimaryContainer

                            SequentialAnimation on opacity {
                                loops: Animation.Infinite
                                NumberAnimation {
                                    to: 0.6
                                    duration: 2000
                                    easing.type: Easing.InOutSine
                                }
                                NumberAnimation {
                                    to: 1
                                    duration: 2000
                                    easing.type: Easing.InOutSine
                                }
                            }
                        }
                    }

                    // Branding Text
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            text: "ZENITH"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 36
                            font.weight: Font.Bold
                            font.letterSpacing: 6
                            color: M3Theme.m3OnSurface
                        }

                        Text {
                            text: "Developer Shell for Wayland"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        RowLayout {
                            Layout.topMargin: 12
                            spacing: 10

                            // Version badge
                            Rectangle {
                                width: versionLabel.width + 20
                                height: 28
                                radius: 14
                                color: M3Theme.m3SurfaceContainerHighest

                                Text {
                                    id: versionLabel
                                    anchors.centerIn: parent
                                    text: Service.UpdateService.currentVersion
                                    font.family: "JetBrains Mono, monospace"
                                    font.pixelSize: 12
                                    color: M3Theme.m3OnSurface
                                }
                            }

                            // Update available badge
                            Rectangle {
                                visible: Service.UpdateService.updateAvailable
                                width: updateRow.width + 16
                                height: 28
                                radius: 14
                                color: M3Theme.m3ErrorContainer

                                RowLayout {
                                    id: updateRow
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Text {
                                        text: "update"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 14
                                        color: M3Theme.m3OnErrorContainer
                                    }

                                    Text {
                                        text: "Update Available"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnErrorContainer
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Service.UpdateService.openReleasePage()
                                }
                            }

                            // Status badge (when up to date)
                            Rectangle {
                                visible: !Service.UpdateService.updateAvailable
                                width: statusRow.width + 16
                                height: 28
                                radius: 14
                                color: M3Theme.m3TertiaryContainer

                                RowLayout {
                                    id: statusRow
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Text {
                                        text: "check_circle"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 14
                                        color: M3Theme.m3OnTertiaryContainer
                                    }

                                    Text {
                                        text: "Up to date"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnTertiaryContainer
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Version & Updates Section
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: versionColumn.implicitHeight + 32
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh

                ColumnLayout {
                    id: versionColumn
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "system_update"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: M3Theme.m3Primary
                        }

                        Text {
                            text: "VERSION & UPDATES"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            font.letterSpacing: 1
                            color: M3Theme.m3Primary
                        }
                    }

                    // Version info grid
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        rowSpacing: 8
                        columnSpacing: 16

                        Text {
                            text: "Installed Version"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 13
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        Text {
                            text: Service.UpdateService.currentVersion
                            font.family: "JetBrains Mono, monospace"
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurface
                        }

                        Text {
                            text: "Latest Version"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 13
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        Text {
                            text: Service.GitHubService.latestVersion || "Checking..."
                            font.family: "JetBrains Mono, monospace"
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            color: Service.UpdateService.updateAvailable ? M3Theme.m3Error : M3Theme.m3OnSurface
                        }
                    }

                    // Update actions row
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        spacing: 12

                        // Check for updates button
                        Rectangle {
                            Layout.preferredWidth: checkUpdatesRow.width + 24
                            Layout.preferredHeight: 36
                            radius: 18
                            color: checkUpdatesMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainer

                            Behavior on color { ColorAnimation { duration: 150 } }

                            RowLayout {
                                id: checkUpdatesRow
                                anchors.centerIn: parent
                                spacing: 8

                                Text {
                                    text: Service.GitHubService.isFetching ? "sync" : "refresh"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 16
                                    color: M3Theme.m3Primary

                                    RotationAnimation on rotation {
                                        running: Service.GitHubService.isFetching
                                        loops: Animation.Infinite
                                        from: 0
                                        to: 360
                                        duration: 1000
                                    }
                                }

                                Text {
                                    text: Service.GitHubService.isFetching ? "Checking..." : "Check for Updates"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: M3Theme.m3OnSurface
                                }
                            }

                            MouseArea {
                                id: checkUpdatesMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Service.GitHubService.refresh()
                            }
                        }

                        // View release button (only when update available)
                        Rectangle {
                            visible: Service.UpdateService.updateAvailable
                            Layout.preferredWidth: viewReleaseRow.width + 24
                            Layout.preferredHeight: 36
                            radius: 18
                            color: viewReleaseMA.containsMouse ? M3Theme.m3PrimaryContainer : M3Theme.m3Primary

                            Behavior on color { ColorAnimation { duration: 150 } }

                            RowLayout {
                                id: viewReleaseRow
                                anchors.centerIn: parent
                                spacing: 8

                                Text {
                                    text: "open_in_new"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 16
                                    color: M3Theme.m3OnPrimary
                                }

                                Text {
                                    text: "View Release"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: M3Theme.m3OnPrimary
                                }
                            }

                            MouseArea {
                                id: viewReleaseMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Service.UpdateService.openReleasePage()
                            }
                        }
                    }
                }
            }

            // Features Grid
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 12
                columnSpacing: 12

                Repeater {
                    model: [
                        {
                            icon: "speed",
                            title: "Blazing Fast",
                            desc: "Built on Qt6 & Quickshell"
                        },
                        {
                            icon: "code",
                            title: "Developer First",
                            desc: "IPC commands for everything"
                        },
                        {
                            icon: "palette",
                            title: "Themeable",
                            desc: "Catppuccin & custom themes"
                        },
                        {
                            icon: "memory",
                            title: "Lightweight",
                            desc: "Minimal resource usage"
                        }
                    ]

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 80
                        radius: 16
                        color: M3Theme.m3SurfaceContainerHigh

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 14

                            Rectangle {
                                width: 48
                                height: 48
                                radius: 14
                                color: M3Theme.m3PrimaryContainer

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.icon
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 24
                                    color: M3Theme.m3OnPrimaryContainer
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: modelData.title
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 14
                                    font.weight: Font.Medium
                                    color: M3Theme.m3OnSurface
                                }

                                Text {
                                    text: modelData.desc
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 12
                                    color: M3Theme.m3OnSurfaceVariant
                                }
                            }
                        }
                    }
                }
            }

            // Quick Commands Section
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: commandsColumn.implicitHeight + 32
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh

                ColumnLayout {
                    id: commandsColumn
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "keyboard_command_key"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: M3Theme.m3Primary
                        }

                        Text {
                            text: "QUICK COMMANDS"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            font.letterSpacing: 1
                            color: M3Theme.m3Primary
                        }
                    }

                    // Command list
                    Repeater {
                        model: [
                            {
                                cmd: "qs ipc call shell settings",
                                desc: "Open settings"
                            },
                            {
                                cmd: "qs ipc call shell theme zenith",
                                desc: "Set theme"
                            },
                            {
                                cmd: "qs ipc call shell welcome",
                                desc: "Show welcome"
                            }
                        ]

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 44
                            radius: 10
                            color: M3Theme.m3SurfaceContainer

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 14
                                spacing: 12

                                Text {
                                    text: modelData.cmd
                                    font.family: "JetBrains Mono, Consolas, monospace"
                                    font.pixelSize: 12
                                    color: M3Theme.m3Primary
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: modelData.desc
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 11
                                    color: M3Theme.m3OnSurfaceVariant
                                }
                            }
                        }
                    }
                }
            }

            // Links Section
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: linksColumn.implicitHeight + 32
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh

                ColumnLayout {
                    id: linksColumn
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.bottomMargin: 8
                        spacing: 8

                        Text {
                            text: "link"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: M3Theme.m3Primary
                        }

                        Text {
                            text: "LINKS & RESOURCES"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            font.letterSpacing: 1
                            color: M3Theme.m3Primary
                        }
                    }

                    SettingsItem {
                        label: "Documentation"
                        description: "Learn how to customize Zenith"
                        icon: "menu_book"
                        showChevron: true
                    }

                    SettingsItem {
                        label: "Source Code"
                        description: "github.com/outfoxxed/quickshell"
                        icon: "code"
                        showChevron: true
                    }

                    SettingsItem {
                        label: "Report Issue"
                        description: "Found a bug? Let us know"
                        icon: "bug_report"
                        showChevron: true
                    }
                }
            }

            // System Info
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: sysColumn.implicitHeight + 32
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh

                ColumnLayout {
                    id: sysColumn
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.bottomMargin: 8
                        spacing: 8

                        Text {
                            text: "info"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: M3Theme.m3Primary
                        }

                        Text {
                            text: "SYSTEM INFO"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            font.letterSpacing: 1
                            color: M3Theme.m3Primary
                        }
                    }

                    SettingsItem {
                        label: "Desktop"
                        description: Quickshell.env("XDG_CURRENT_DESKTOP") || "Unknown"
                        icon: "desktop_windows"
                        showChevron: false
                    }

                    SettingsItem {
                        label: "Session Type"
                        description: Quickshell.env("XDG_SESSION_TYPE") || "Unknown"
                        icon: "layers"
                        showChevron: false
                    }

                    SettingsItem {
                        label: "Shell Theme"
                        description: M3Theme.currentTheme.charAt(0).toUpperCase() + M3Theme.currentTheme.slice(1)
                        icon: "palette"
                        showChevron: false
                    }
                }
            }

            // Credits
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 72
                radius: 20
                color: M3Theme.m3SurfaceContainer

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 12

                    Text {
                        text: "favorite"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3Error
                    }

                    Text {
                        text: "Made with love for developers"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }
            }
        }
    }

    // ========================================
    // LOCATION SECTION
    // ========================================
    Component {
        id: locationContent

        ColumnLayout {
            spacing: 20

            // Hero
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 160
                radius: 28
                color: M3Theme.m3PrimaryContainer
                clip: true

                Text {
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.rightMargin: -20
                    anchors.bottomMargin: -20
                    text: "location_on"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 160
                    color: M3Theme.m3OnPrimaryContainer
                    opacity: 0.1
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 4

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: Service.SettingsService.locationName || "Location not set"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 24
                        font.weight: Font.Medium
                        color: M3Theme.m3OnPrimaryContainer
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: Service.SettingsService.weatherEnabled ? "Weather enabled" : "Weather disabled"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        color: M3Theme.m3OnPrimaryContainer
                        opacity: 0.8
                    }
                }
            }

            // Location Input
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 156
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    RowLayout {
                        Text {
                            text: "location_city"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 20
                            color: M3Theme.m3Primary
                        }
                        Text {
                            text: "LOCATION NAME"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            font.letterSpacing: 1
                            color: M3Theme.m3Primary
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 50
                        radius: 12
                        color: M3Theme.m3SurfaceContainerHighest

                        TextInput {
                            id: locInput
                            anchors.fill: parent
                            anchors.margins: 12
                            text: Service.SettingsService.locationName
                            color: M3Theme.m3OnSurface
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 16
                            verticalAlignment: TextInput.AlignVCenter
                            onEditingFinished: Service.SettingsService.setLocationName(text)

                            Text {
                                anchors.fill: parent
                                text: "Enter city name (e.g. London)"
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: 0.5
                                visible: parent.text === "" && !parent.activeFocus
                                verticalAlignment: TextInput.AlignVCenter
                            }
                        }

                        // Save/Enter indicator
                        Rectangle {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.rightMargin: 12
                            width: 28
                            height: 28
                            radius: 14
                            color: locInput.activeFocus ? M3Theme.m3Primary : "transparent"
                            visible: locInput.activeFocus

                            Text {
                                anchors.centerIn: parent
                                text: "keyboard_return"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 18
                                color: M3Theme.m3OnPrimary
                            }
                        }
                    }

                    // Feedback row
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: Service.LocationService.isFetchingWeather ? "sync" : (Service.LocationService.coordinatesReady ? "check_circle" : "info")
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 16
                            color: Service.LocationService.isFetchingWeather ? M3Theme.m3Primary : (Service.LocationService.coordinatesReady ? M3Theme.m3Primary : M3Theme.m3Error)

                            RotationAnimator on rotation {
                                from: 0
                                to: 360
                                duration: 1000
                                loops: Animation.Infinite
                                running: Service.LocationService.isFetchingWeather
                            }
                        }

                        Text {
                            text: Service.LocationService.isFetchingWeather ? "Resolving location..." : (Service.LocationService.coordinatesReady ? "Found: " + Service.LocationService.stableName : "Location not found")
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 13
                            color: Service.LocationService.isFetchingWeather ? M3Theme.m3Primary : (Service.LocationService.coordinatesReady ? M3Theme.m3OnSurfaceVariant : M3Theme.m3Error)
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            // Weather Toggle - Styled like a Settings Item
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 72
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    // Icon container
                    Rectangle {
                        width: 36
                        height: 36
                        radius: 10
                        color: Service.SettingsService.weatherEnabled ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainerHighest

                        Text {
                            anchors.centerIn: parent
                            text: "cloud"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 20
                            color: Service.SettingsService.weatherEnabled ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: "Weather Integration"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 16
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurface
                        }

                        Text {
                            text: "Fetch weather data for the selected location"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            color: M3Theme.m3OnSurfaceVariant
                        }
                    }

                    Item { Layout.fillWidth: true }

                    // M3 Switch for Weather
                    Rectangle {
                        width: 52
                        height: 32
                        radius: 16
                        color: Service.SettingsService.weatherEnabled ? M3Theme.m3Primary : M3Theme.m3SurfaceVariant
                        border.width: Service.SettingsService.weatherEnabled ? 0 : 2
                        border.color: M3Theme.m3Outline

                        Behavior on color { ColorAnimation { duration: 200 } }

                        Rectangle {
                            width: Service.SettingsService.weatherEnabled ? 24 : 16
                            height: Service.SettingsService.weatherEnabled ? 24 : 16
                            radius: width / 2
                            anchors.verticalCenter: parent.verticalCenter
                            x: Service.SettingsService.weatherEnabled ? (parent.width - width - 4) : 4
                            color: Service.SettingsService.weatherEnabled ? M3Theme.m3OnPrimary : M3Theme.m3Outline

                            Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                            Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                            Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation { duration: 200 } }

                            Text {
                                anchors.centerIn: parent
                                text: "check"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 14
                                color: M3Theme.m3Primary
                                opacity: Service.SettingsService.weatherEnabled ? 1 : 0
                                Behavior on opacity { NumberAnimation { duration: 150 } }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Service.SettingsService.setWeatherEnabled(!Service.SettingsService.weatherEnabled)
                        }
                    }
                }
            }
            // Night Light settings moved to Display tab

            // Start Screen Timeout Settings
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: screenTimeoutColumn.implicitHeight + 32
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh

                ColumnLayout {
                    id: screenTimeoutColumn
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 16

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Rectangle {
                            width: 36
                            height: 36
                            radius: 10
                            color: M3Theme.m3SecondaryContainer

                            Text {
                                anchors.centerIn: parent
                                text: "screen_lock_portrait"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 20
                                color: M3Theme.m3OnSecondaryContainer
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: "Screen Timeout & Lock"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 16
                                font.weight: Font.Medium
                                color: M3Theme.m3OnSurface
                            }

                            Text {
                                text: "Auto-lock and screen off settings"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 12
                                color: M3Theme.m3OnSurfaceVariant
                            }
                        }

                        Item { Layout.fillWidth: true }

                        // M3 Switch for Screen Timeout
                        Rectangle {
                            width: 52
                            height: 32
                            radius: 16
                            color: Service.SettingsService.screenTimeoutEnabled ? M3Theme.m3Primary : M3Theme.m3SurfaceVariant
                            border.width: Service.SettingsService.screenTimeoutEnabled ? 0 : 2
                            border.color: M3Theme.m3Outline

                            Behavior on color { ColorAnimation { duration: 200 } }

                            Rectangle {
                                width: Service.SettingsService.screenTimeoutEnabled ? 24 : 16
                                height: Service.SettingsService.screenTimeoutEnabled ? 24 : 16
                                radius: width / 2
                                anchors.verticalCenter: parent.verticalCenter
                                x: Service.SettingsService.screenTimeoutEnabled ? (parent.width - width - 4) : 4
                                color: Service.SettingsService.screenTimeoutEnabled ? M3Theme.m3OnPrimary : M3Theme.m3Outline

                                Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                                Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                                Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                                Behavior on color { ColorAnimation { duration: 200 } }

                                Text {
                                    anchors.centerIn: parent
                                    text: "check"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 14
                                    color: M3Theme.m3Primary
                                    opacity: Service.SettingsService.screenTimeoutEnabled ? 1 : 0
                                    Behavior on opacity { NumberAnimation { duration: 150 } }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Service.SettingsService.setScreenTimeoutEnabled(!Service.SettingsService.screenTimeoutEnabled)
                            }
                        }
                    }

                    // Separator
                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: M3Theme.m3Outline
                        opacity: 0.2
                        visible: Service.SettingsService.screenTimeoutEnabled
                    }

                    // Configuration controls (only visible if enabled)
                    ColumnLayout {
                        visible: Service.SettingsService.screenTimeoutEnabled
                        Layout.fillWidth: true
                        spacing: 12

                        // Timeout Duration
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: "Screen timeout: " + (Service.SettingsService.screenTimeoutMinutes === 0 ? "Never" : Service.SettingsService.screenTimeoutMinutes + " min")
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 14
                                color: M3Theme.m3OnSurface
                            }

                            // M3 Slider for timeout
                            Item {
                                Layout.fillWidth: true
                                height: 20

                                property int sliderValue: Service.SettingsService.screenTimeoutMinutes
                                property int minVal: 1
                                property int maxVal: 30
                                property real normalizedValue: (sliderValue - minVal) / (maxVal - minVal)

                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    height: 4
                                    radius: 2
                                    color: M3Theme.m3SurfaceVariant

                                    Rectangle {
                                        anchors.left: parent.left
                                        anchors.top: parent.top
                                        anchors.bottom: parent.bottom
                                        width: Math.max(4, parent.width * parent.parent.normalizedValue)
                                        radius: 2
                                        color: M3Theme.m3Primary
                                    }
                                }

                                Rectangle {
                                    width: 20
                                    height: 20
                                    radius: 10
                                    x: Math.max(0, Math.min(parent.width - width, (parent.width - width) * parent.normalizedValue))
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: M3Theme.m3Primary

                                    scale: timeoutMA.pressed ? 1.2 : (timeoutMA.containsMouse ? 1.1 : 1.0)
                                    Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }
                                }

                                MouseArea {
                                    id: timeoutMA
                                    anchors.fill: parent
                                    anchors.margins: -10
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor

                                    onPressed: function(mouse) { updateSlider(mouse) }
                                    onPositionChanged: function(mouse) { if (pressed) updateSlider(mouse) }

                                    function updateSlider(mouse) {
                                        var normalized = Math.max(0, Math.min(1, mouse.x / parent.width))
                                        var newVal = Math.round(parent.minVal + normalized * (parent.maxVal - parent.minVal))
                                        if (newVal !== parent.sliderValue) {
                                            Service.SettingsService.setScreenTimeoutMinutes(newVal)
                                        }
                                    }
                                }
                            }
                        }

                        // Lock on Timeout Toggle
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 16

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: "Lock on Timeout"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 14
                                    color: M3Theme.m3OnSurface
                                }
                                Text {
                                    text: "Lock screen when display turns off"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 12
                                    color: M3Theme.m3OnSurfaceVariant
                                    opacity: 0.7
                                }
                            }

                            Item { Layout.fillWidth: true }

                            // M3 Switch
                            Rectangle {
                                width: 52
                                height: 32
                                radius: 16
                                color: Service.SettingsService.lockOnTimeout ? M3Theme.m3Primary : M3Theme.m3SurfaceVariant
                                border.width: Service.SettingsService.lockOnTimeout ? 0 : 2
                                border.color: M3Theme.m3Outline

                                Behavior on color { ColorAnimation { duration: 200 } }

                                Rectangle {
                                    width: Service.SettingsService.lockOnTimeout ? 24 : 16
                                    height: Service.SettingsService.lockOnTimeout ? 24 : 16
                                    radius: width / 2
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: Service.SettingsService.lockOnTimeout ? (parent.width - width - 4) : 4
                                    color: Service.SettingsService.lockOnTimeout ? M3Theme.m3OnPrimary : M3Theme.m3Outline

                                    Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                                    Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                                    Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                                    Behavior on color { ColorAnimation { duration: 200 } }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "check"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 14
                                        color: M3Theme.m3Primary
                                        opacity: Service.SettingsService.lockOnTimeout ? 1 : 0
                                        Behavior on opacity { NumberAnimation { duration: 150 } }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Service.SettingsService.setLockOnTimeout(!Service.SettingsService.lockOnTimeout)
                                }
                            }
                        }

                        // Lock on Suspend Toggle
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 16

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: "Lock on Suspend"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 14
                                    color: M3Theme.m3OnSurface
                                }
                                Text {
                                    text: "Lock screen when system suspends"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 12
                                    color: M3Theme.m3OnSurfaceVariant
                                    opacity: 0.7
                                }
                            }

                            Item { Layout.fillWidth: true }

                            // M3 Switch
                            Rectangle {
                                width: 52
                                height: 32
                                radius: 16
                                color: Service.SettingsService.lockOnSuspend ? M3Theme.m3Primary : M3Theme.m3SurfaceVariant
                                border.width: Service.SettingsService.lockOnSuspend ? 0 : 2
                                border.color: M3Theme.m3Outline

                                Behavior on color { ColorAnimation { duration: 200 } }

                                Rectangle {
                                    width: Service.SettingsService.lockOnSuspend ? 24 : 16
                                    height: Service.SettingsService.lockOnSuspend ? 24 : 16
                                    radius: width / 2
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: Service.SettingsService.lockOnSuspend ? (parent.width - width - 4) : 4
                                    color: Service.SettingsService.lockOnSuspend ? M3Theme.m3OnPrimary : M3Theme.m3Outline

                                    Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                                    Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                                    Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                                    Behavior on color { ColorAnimation { duration: 200 } }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "check"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 14
                                        color: M3Theme.m3Primary
                                        opacity: Service.SettingsService.lockOnSuspend ? 1 : 0
                                        Behavior on opacity { NumberAnimation { duration: 150 } }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Service.SettingsService.setLockOnSuspend(!Service.SettingsService.lockOnSuspend)
                                }
                            }
                        }
                    }
                }
            }
            // End Screen Timeout Settings
        }
    }

    // Wallpaper Picker
    WallpaperPicker {
        id: wallpaperPicker
    }

    // Icon Picker
    IconPickerDialog {
        id: iconPicker
        onIconSelected: iconName => {
            Service.SettingsService.setDashboardIcon(iconName);
        }
    }
}
