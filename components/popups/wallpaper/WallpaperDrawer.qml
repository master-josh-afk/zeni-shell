import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import "."
import "../../theme"
import "../../../service" as Service

// Material 3 Side-Sliding Wallpaper Drawer
PanelWindow {
    id: wallpaperDrawer

    property bool isOpen: false
    property string homePath: Quickshell.env("HOME") || "/home"
    property string currentPath: homePath + "/Pictures"
    property var imageExtensions: [".png", ".jpg", ".jpeg", ".webp", ".bmp", ".gif"]
    property var imageFiles: []
    property var folders: []
    property string selectedImage: ""
    property string hoveredImage: ""
    property bool isLoading: false
    

    // Quick access locations
    property var quickPaths: [
        {
            name: "Pictures",
            path: homePath + "/Pictures",
            icon: "image"
        },
        {
            name: "Wallpapers",
            path: homePath + "/Pictures/Wallpapers",
            icon: "wallpaper"
        },
        {
            name: "Downloads",
            path: homePath + "/Downloads",
            icon: "download"
        },
        {
            name: "Home",
            path: homePath,
            icon: "home"
        }
    ]

    visible: isOpen

    anchors {
        top: true
        bottom: true
        right: true
    }
    
    Shortcut {
        sequence:"esc"
        onActivated: {
            if (isOpen) {
                close();
            }
        }
    }

    implicitWidth: 480

    color: "transparent"

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Keyboard handling
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            close();
            event.accepted = true;
        }
    }

    function open() {
        selectedImage = Service.WallpaperService.wallpaperPath || "";
        if (selectedImage !== "") {
            currentPath = selectedImage.substring(0, selectedImage.lastIndexOf("/"));
        }
        loadDirectory();
        isOpen = true;
    }

    function close() {
        isOpen = false;
    }

    function loadDirectory() {
        isLoading = true;
        imageFiles = [];
        folders = [];
        dirListProcess.running = true;
    }

    function isImage(filename) {
        var lower = filename.toLowerCase();
        for (var i = 0; i < imageExtensions.length; i++) {
            if (lower.endsWith(imageExtensions[i]))
                return true;
        }
        return false;
    }

    function getFileName(path) {
        return path.substring(path.lastIndexOf("/") + 1);
    }

    function navigateTo(path) {
        currentPath = path;
        loadDirectory();
    }

    function navigateUp() {
        var parts = currentPath.split("/");
        parts.pop();
        currentPath = parts.join("/") || "/";
        loadDirectory();
    }

    function applyWallpaper(path) {
        selectedImage = path;
        Service.WallpaperService.setWallpaper(path);
    }

    // Directory listing process
    Process {
        id: dirListProcess
        command: ["sh", "-c", "find '" + currentPath + "' -maxdepth 1 \\( -type f -o -type d \\) 2>/dev/null | sort"]

        property var tempImages: []
        property var tempFolders: []

        onStarted: {
            tempImages = [];
            tempFolders = [];
        }

        stdout: SplitParser {
            onRead: data => {
                const path = data.trim();
                if (path === "" || path === wallpaperDrawer.currentPath)
                    return;

                const name = wallpaperDrawer.getFileName(path);
                if (name.startsWith("."))
                    return;

                if (wallpaperDrawer.isImage(path)) {
                    dirListProcess.tempImages.push(path);
                } else {
                    // Check if it's a directory by trying to see if path has no extension
                    const lastDot = name.lastIndexOf(".");
                    const lastSlash = name.lastIndexOf("/");
                    if (lastDot <= lastSlash || lastDot === -1) {
                        dirListProcess.tempFolders.push({
                            name: name,
                            path: path
                        });
                    }
                }
            }
        }

        onExited: {
            wallpaperDrawer.imageFiles = tempImages;
            wallpaperDrawer.folders = tempFolders;
            wallpaperDrawer.isLoading = false;
        }
    }

    // Scrim background
    Rectangle {
        id: scrim
        anchors.fill: parent
        anchors.rightMargin: drawerPanel.width
        color: "#000000"
        opacity: wallpaperDrawer.isOpen ? 0.5 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animVerySlow
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: wallpaperDrawer.close()
        }
    }

    // Main drawer panel
    Rectangle {
        id: drawerPanel
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: 480

        color: M3Theme.m3SurfaceContainer

        // Left border
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1
            color: M3Theme.m3OutlineVariant
        }

        // Slide animation
        transform: Translate {
            x: wallpaperDrawer.isOpen ? 0 : drawerPanel.width

            Behavior on x {
                NumberAnimation {
                    duration: 350
                    easing.type: Easing.OutCubic
                }
            }
        }
        

        // Content opacity animation
        opacity: wallpaperDrawer.isOpen ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // ========================================
            // Header
            // ========================================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 72
                color: "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 16
                    spacing: 16

                    Text {
                        text: "wallpaper"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 28
                        color: M3Theme.m3Primary
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: "Wallpapers"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 20
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurface
                        }

                        Text {
                            text: imageFiles.length + " images"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            color: M3Theme.m3OnSurfaceVariant
                        }
                    }

                    // Close button
                    Rectangle {
                        width: 40
                        height: 40
                        radius: 20
                        color: closeMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                        Behavior on color {
                            ColorAnimation {
                                duration: M3Theme.animNormal
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "close"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 24
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        MouseArea {
                            id: closeMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: wallpaperDrawer.close()
                        }
                    }
                }
            }

            // Divider
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: M3Theme.m3OutlineVariant
            }

            // ========================================
            // Quick Access Chips
            // ========================================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 64
                color: "transparent"

                ScrollView {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    anchors.topMargin: 12
                    anchors.bottomMargin: 12

                    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                    ScrollBar.vertical.policy: ScrollBar.AlwaysOff

                    Row {
                        spacing: 8

                        Repeater {
                            model: wallpaperDrawer.quickPaths

                            Rectangle {
                                property bool isActive: wallpaperDrawer.currentPath === modelData.path
                                property bool isHovered: chipMA.containsMouse

                                height: 36
                                width: chipRow.width + 24
                                radius: 18
                                color: isActive ? M3Theme.m3SecondaryContainer : (isHovered ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh)

                                Behavior on color {
                                    ColorAnimation {
                                        duration: M3Theme.animNormal
                                    }
                                }

                                Row {
                                    id: chipRow
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Text {
                                        text: modelData.icon
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 18
                                        color: parent.parent.isActive ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant
                                        anchors.verticalCenter: parent.verticalCenter
                                    }

                                    Text {
                                        text: modelData.name
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 13
                                        font.weight: Font.Medium
                                        color: parent.parent.isActive ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }

                                MouseArea {
                                    id: chipMA
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: wallpaperDrawer.navigateTo(modelData.path)
                                }
                            }
                        }
                    }
                }
            }

            // ========================================
            // Path breadcrumb
            // ========================================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                color: M3Theme.m3SurfaceContainerHigh

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 8

                    // Back button
                    Rectangle {
                        width: 32
                        height: 32
                        radius: 16
                        color: backMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
                        visible: currentPath !== "/"

                        Behavior on color {
                            ColorAnimation {
                                duration: M3Theme.animNormal
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "arrow_back"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 20
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        MouseArea {
                            id: backMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: wallpaperDrawer.navigateUp()
                        }
                    }

                    // Current path
                    Text {
                        Layout.fillWidth: true
                        text: currentPath.replace(homePath, "~")
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        color: M3Theme.m3OnSurfaceVariant
                        elide: Text.ElideMiddle
                    }

                    // Refresh button
                    Rectangle {
                        width: 32
                        height: 32
                        radius: 16
                        color: refreshMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                        Behavior on color {
                            ColorAnimation {
                                duration: M3Theme.animNormal
                            }
                        }

                        Text {
                            id: refreshIcon
                            anchors.centerIn: parent
                            text: "refresh"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 20
                            color: M3Theme.m3OnSurfaceVariant

                            RotationAnimation on rotation {
                                running: wallpaperDrawer.isLoading
                                from: 0
                                to: 360
                                duration: 800
                                loops: Animation.Infinite
                            }
                        }

                        MouseArea {
                            id: refreshMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: wallpaperDrawer.loadDirectory()
                        }
                    }
                }
            }

            // ========================================
            // Folders (if any)
            // ========================================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: folders.length > 0 ? Math.min(foldersFlow.implicitHeight + 32, 120) : 0
                color: "transparent"
                visible: folders.length > 0
                clip: true

                Behavior on Layout.preferredHeight {
                    NumberAnimation {
                        duration: M3Theme.animMedium
                        easing.type: Easing.OutCubic
                    }
                }

                Flickable {
                    anchors.fill: parent
                    anchors.margins: 16
                    contentHeight: foldersFlow.implicitHeight
                    clip: true

                    Flow {
                        id: foldersFlow
                        width: parent.width
                        spacing: 8

                        Repeater {
                            model: wallpaperDrawer.folders

                            Rectangle {
                                property bool isHovered: folderMA.containsMouse

                                width: folderRow.width + 20
                                height: 32
                                radius: 8
                                color: isHovered ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh

                                Behavior on color {
                                    ColorAnimation {
                                        duration: M3Theme.animNormal
                                    }
                                }

                                Row {
                                    id: folderRow
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Text {
                                        text: "folder"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 16
                                        color: M3Theme.m3Primary
                                        anchors.verticalCenter: parent.verticalCenter
                                    }

                                    Text {
                                        text: modelData.name
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 12
                                        color: M3Theme.m3OnSurface
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }

                                MouseArea {
                                    id: folderMA
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: wallpaperDrawer.navigateTo(modelData.path)
                                }
                            }
                        }
                    }
                }
            }

            // Divider before images
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                Layout.leftMargin: 16
                Layout.rightMargin: 16
                color: M3Theme.m3OutlineVariant
                visible: folders.length > 0
            }

            // ========================================
            // Image Grid
            // ========================================
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                // Loading state
                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 16
                    visible: wallpaperDrawer.isLoading

                    BusyIndicator {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 48
                        Layout.preferredHeight: 48
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Loading images..."
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }

                // Empty state
                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 16
                    visible: !wallpaperDrawer.isLoading && imageFiles.length === 0

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "image_not_supported"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 64
                        color: M3Theme.m3OnSurfaceVariant
                        opacity: 0.5
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "No images found"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Try a different folder"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        color: M3Theme.m3OnSurfaceVariant
                        opacity: 0.7
                    }
                }

                // Images grid
                GridView {
                    id: imagesGrid
                    anchors.fill: parent
                    anchors.margins: 12
                    visible: !wallpaperDrawer.isLoading && imageFiles.length > 0

                    cellWidth: (width - 12) / 2
                    cellHeight: cellWidth * 0.65

                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    model: wallpaperDrawer.imageFiles

                    // Smooth scrolling
                    flickDeceleration: 1500
                    maximumFlickVelocity: 2000

                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded

                        contentItem: Rectangle {
                            implicitWidth: 4
                            radius: 2
                            color: M3Theme.m3OnSurfaceVariant
                            opacity: 0.4
                        }
                    }

                    delegate: Item {
                        width: imagesGrid.cellWidth
                        height: imagesGrid.cellHeight

                        Rectangle {
                            id: imageCard
                            anchors.fill: parent
                            anchors.margins: 6
                            radius: 16
                            color: M3Theme.m3SurfaceContainerHigh
                            clip: true

                            property bool isSelected: modelData === wallpaperDrawer.selectedImage
                            property bool isHovered: imageMA.containsMouse

                            // Image thumbnail
                            Image {
                                id: thumbnail
                                anchors.fill: parent
                                source: "file://" + modelData
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: true
                                sourceSize.width: 400
                                sourceSize.height: 300

                                // Fade in animation
                                opacity: status === Image.Ready ? 1 : 0
                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: M3Theme.animVerySlow
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }

                            // Loading placeholder
                            Rectangle {
                                anchors.fill: parent
                                color: M3Theme.m3SurfaceContainerHighest
                                visible: thumbnail.status !== Image.Ready

                                Text {
                                    anchors.centerIn: parent
                                    text: "image"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 32
                                    color: M3Theme.m3OnSurfaceVariant
                                    opacity: 0.3
                                }
                            }

                            // Hover overlay
                            Rectangle {
                                anchors.fill: parent
                                color: "#000000"
                                opacity: imageCard.isHovered ? 0.3 : 0

                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: M3Theme.animNormal
                                    }
                                }
                            }

                            // Selection ring
                            Rectangle {
                                anchors.fill: parent
                                radius: 16
                                color: "transparent"
                                border.color: imageCard.isSelected ? M3Theme.m3Primary : "transparent"
                                border.width: 3

                                Behavior on border.color {
                                    ColorAnimation {
                                        duration: M3Theme.animNormal
                                    }
                                }
                            }

                            // Selected checkmark
                            Rectangle {
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: 8
                                width: 28
                                height: 28
                                radius: 14
                                color: M3Theme.m3Primary
                                visible: imageCard.isSelected

                                scale: imageCard.isSelected ? 1 : 0

                                Behavior on scale {
                                    NumberAnimation {
                                        duration: M3Theme.animMedium
                                        easing.type: Easing.OutBack
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: "check"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 18
                                    color: M3Theme.m3OnPrimary
                                }
                            }

                            // Apply button on hover
                            Rectangle {
                                anchors.bottom: parent.bottom
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.margins: 8
                                height: 36
                                radius: 18
                                color: M3Theme.m3Primary
                                visible: imageCard.isHovered && !imageCard.isSelected

                                opacity: imageCard.isHovered ? 1 : 0

                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: M3Theme.animNormal
                                    }
                                }

                                Row {
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Text {
                                        text: "check"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 18
                                        color: M3Theme.m3OnPrimary
                                        anchors.verticalCenter: parent.verticalCenter
                                    }

                                    Text {
                                        text: "Apply"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 13
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnPrimary
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                            }

                            // Scale animation on hover
                            scale: imageCard.isHovered ? 1.02 : 1.0

                            Behavior on scale {
                                NumberAnimation {
                                    duration: M3Theme.animNormal
                                    easing.type: Easing.OutCubic
                                }
                            }

                            MouseArea {
                                id: imageMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: wallpaperDrawer.applyWallpaper(modelData)
                            }
                        }
                    }

                    // Add entrance animation for items
                    add: Transition {
                        NumberAnimation {
                            property: "opacity"
                            from: 0
                            to: 1
                            duration: M3Theme.animVerySlow
                        }
                        NumberAnimation {
                            property: "scale"
                            from: 0.8
                            to: 1
                            duration: M3Theme.animVerySlow
                            easing.type: Easing.OutCubic
                        }
                    }

                    displaced: Transition {
                        NumberAnimation {
                            properties: "x,y"
                            duration: M3Theme.animVerySlow
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }

            // ========================================
            // Bottom info bar
            // ========================================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 56
                color: M3Theme.m3SurfaceContainerHigh

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    // Current wallpaper indicator
                    Rectangle {
                        width: 40
                        height: 40
                        radius: 8
                        color: M3Theme.m3SurfaceContainerHighest
                        clip: true

                        Image {
                            anchors.fill: parent
                            source: selectedImage ? "file://" + selectedImage : ""
                            fillMode: Image.PreserveAspectCrop
                            visible: selectedImage !== ""
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "wallpaper"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 20
                            color: M3Theme.m3OnSurfaceVariant
                            visible: selectedImage === ""
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: selectedImage ? wallpaperDrawer.getFileName(selectedImage) : "No wallpaper"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurface
                            elide: Text.ElideMiddle
                            Layout.fillWidth: true
                        }

                        Text {
                            text: selectedImage ? "Current wallpaper" : "Select an image"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            color: M3Theme.m3OnSurfaceVariant
                        }
                    }

                    // Done button
                    Rectangle {
                        width: doneRow.width + 24
                        height: 40
                        radius: 20
                        color: doneMA.containsMouse ? M3Theme.m3PrimaryContainer : M3Theme.m3Primary

                        Behavior on color {
                            ColorAnimation {
                                duration: M3Theme.animNormal
                            }
                        }

                        Row {
                            id: doneRow
                            anchors.centerIn: parent
                            spacing: 6

                            Text {
                                text: "Done"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 14
                                font.weight: Font.Medium
                                color: doneMA.containsMouse ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnPrimary
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        MouseArea {
                            id: doneMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: wallpaperDrawer.close()
                        }
                    }
                }
            }
        }
    }
}
