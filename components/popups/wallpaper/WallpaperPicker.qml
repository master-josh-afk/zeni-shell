import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import "."
import "../../theme"
import "../../../service" as Service

// Beautiful Wallpaper Picker with grid view and preview
PanelWindow {
    id: wallpaperPicker

    property string homePath: Quickshell.env("HOME") || "/home"
    property string currentPath: homePath + "/Pictures"
    property var imageExtensions: [".png", ".jpg", ".jpeg", ".webp", ".bmp", ".gif", ".tiff", ".tif"]
    property var folderContents: []
    property var imageFiles: []
    property string selectedImage: ""
    property string previewImage: ""
    property bool isLoading: false

    // Quick access folders
    property var quickFolders: [
        {
            name: "Pictures",
            path: homePath + "/Pictures",
            icon: "image"
        },
        {
            name: "Downloads",
            path: homePath + "/Downloads",
            icon: "download"
        },
        {
            name: "Wallpapers",
            path: homePath + "/Pictures/Wallpapers",
            icon: "wallpaper"
        },
        {
            name: "Home",
            path: homePath,
            icon: "home"
        },
        {
            name: "Root",
            path: "/",
            icon: "folder"
        }
    ]

    signal fileSelected(string path)
    signal cancelled

    visible: false

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }

    color: "transparent"

    function open() {
        selectedImage = Service.WallpaperService.wallpaperPath;
        previewImage = selectedImage;
        currentPath = selectedImage !== "" ? selectedImage.substring(0, selectedImage.lastIndexOf("/")) : homePath + "/Pictures";
        loadDirectory();
        visible = true;
    }

    function close() {
        visible = false;
    }

    function loadDirectory() {
        isLoading = true;
        folderContents = [];
        imageFiles = [];
        dirList.command = ["find", currentPath, "-maxdepth", "1", "-type", "f,d", "-name", "*"];
        dirList.running = true;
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

    function navigateUp() {
        var parts = currentPath.split("/");
        parts.pop();
        var newPath = parts.join("/") || "/";
        currentPath = newPath;
        loadDirectory();
    }

    function navigateTo(path) {
        currentPath = path;
        loadDirectory();
    }

    function selectImage(path) {
        selectedImage = path;
        previewImage = path;
    }

    function applyWallpaper() {
        if (selectedImage !== "") {
            Service.WallpaperService.setWallpaper(selectedImage);
            fileSelected(selectedImage);
            close();
        }
    }

    // Directory listing process
    Process {
        id: dirList

        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                var items = data.trim().split("\n");
                var folders = [];
                var images = [];

                for (var i = 0; i < items.length; i++) {
                    var item = items[i].trim();
                    if (item === "" || item === wallpaperPicker.currentPath)
                        continue;
                    var name = wallpaperPicker.getFileName(item);
                    if (name.startsWith("."))
                        // Skip hidden files

                        continue;
                    if (wallpaperPicker.isImage(name)) {
                        images.push(item);
                    }
                }

                // Sort images by name
                images.sort(function (a, b) {
                    return wallpaperPicker.getFileName(a).localeCompare(wallpaperPicker.getFileName(b));
                });

                wallpaperPicker.imageFiles = images;
                wallpaperPicker.isLoading = false;
            }
        }

        onExited: function (code, status) {
            if (code !== 0) {
                wallpaperPicker.isLoading = false;
            }
        }
    }

    // Get subdirectories
    Process {
        id: subDirList

        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                var items = data.trim().split("\n");
                var folders = [];

                for (var i = 0; i < items.length; i++) {
                    var item = items[i].trim();
                    if (item === "" || item === wallpaperPicker.currentPath)
                        continue;
                    var name = wallpaperPicker.getFileName(item);
                    if (name.startsWith("."))
                        continue;
                    folders.push({
                        path: item,
                        name: name
                    });
                }

                folders.sort(function (a, b) {
                    return a.name.localeCompare(b.name);
                });

                wallpaperPicker.folderContents = folders;
            }
        }
    }

    // Load subdirectories when path changes
    onCurrentPathChanged: {
        subDirList.command = ["find", currentPath, "-maxdepth", "1", "-type", "d"];
        subDirList.running = true;
    }

    // Keyboard shortcuts
    Shortcut {
        sequence: "Escape"
        onActivated: wallpaperPicker.close()
    }

    Shortcut {
        sequence: "Return"
        onActivated: wallpaperPicker.applyWallpaper()
    }

    // Background overlay
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.7)

        MouseArea {
            anchors.fill: parent
            onClicked: wallpaperPicker.cancelled()
        }

        // Main dialog
        Rectangle {
            id: dialog
            anchors.centerIn: parent
            width: Math.min(parent.width - 80, 1100)
            height: Math.min(parent.height - 80, 700)
            color: M3Theme.m3SurfaceContainer
            radius: 28

            // Prevent click-through
            MouseArea {
                anchors.fill: parent
                onClicked: {}
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 0
                spacing: 0

                // ========================================
                // Left Sidebar - Quick Access & Folders
                // ========================================
                Rectangle {
                    Layout.preferredWidth: 240
                    Layout.fillHeight: true
                    color: M3Theme.m3SurfaceContainerHigh
                    radius: 28

                    // Clip right corners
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
                            spacing: 12

                            Rectangle {
                                width: 44
                                height: 44
                                radius: 14
                                color: M3Theme.m3PrimaryContainer

                                Text {
                                    anchors.centerIn: parent
                                    text: "wallpaper"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 24
                                    color: M3Theme.m3OnPrimaryContainer
                                }
                            }

                            ColumnLayout {
                                spacing: 2

                                Text {
                                    text: "Wallpaper"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 18
                                    font.weight: Font.Medium
                                    color: M3Theme.m3OnSurface
                                }

                                Text {
                                    text: "Choose your style"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 12
                                    color: M3Theme.m3OnSurfaceVariant
                                }
                            }
                        }

                        Item {
                            Layout.preferredHeight: 8
                        }

                        // Quick Access Section
                        Text {
                            text: "QUICK ACCESS"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            font.letterSpacing: 0.5
                            color: M3Theme.m3OnSurfaceVariant
                            Layout.leftMargin: 8
                        }

                        Repeater {
                            model: wallpaperPicker.quickFolders

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44
                                radius: 12
                                color: wallpaperPicker.currentPath === modelData.path ? M3Theme.m3SecondaryContainer : (quickMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent")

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

                                    Text {
                                        text: modelData.icon
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 20
                                        color: wallpaperPicker.currentPath === modelData.path ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant
                                    }

                                    Text {
                                        text: modelData.name
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 14
                                        color: wallpaperPicker.currentPath === modelData.path ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface
                                        Layout.fillWidth: true
                                    }
                                }

                                MouseArea {
                                    id: quickMA
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: wallpaperPicker.navigateTo(modelData.path)
                                }
                            }
                        }

                        Item {
                            Layout.preferredHeight: 8
                        }

                        // Subfolders Section
                        Text {
                            text: "FOLDERS"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            font.letterSpacing: 0.5
                            color: M3Theme.m3OnSurfaceVariant
                            Layout.leftMargin: 8
                            visible: wallpaperPicker.folderContents.length > 0
                        }

                        // Scrollable folder list
                        Flickable {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            contentHeight: folderColumn.implicitHeight
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds

                            ColumnLayout {
                                id: folderColumn
                                width: parent.width
                                spacing: 2

                                Repeater {
                                    model: wallpaperPicker.folderContents

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 40
                                        radius: 10
                                        color: folderMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 12
                                            anchors.rightMargin: 12
                                            spacing: 10

                                            Text {
                                                text: "folder"
                                                font.family: "Material Symbols Outlined"
                                                font.pixelSize: 18
                                                color: M3Theme.m3OnSurfaceVariant
                                            }

                                            Text {
                                                text: modelData.name
                                                font.family: M3Theme.fontFamily
                                                font.pixelSize: 13
                                                color: M3Theme.m3OnSurface
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }
                                        }

                                        MouseArea {
                                            id: folderMA
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: wallpaperPicker.navigateTo(modelData.path)
                                        }
                                    }
                                }
                            }
                        }

                        // Fit Mode Section
                        Item {
                            Layout.preferredHeight: 4
                        }

                        Text {
                            text: "FIT MODE"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            font.letterSpacing: 0.5
                            color: M3Theme.m3OnSurfaceVariant
                            Layout.leftMargin: 8
                        }

                        // Fit mode buttons
                        Flow {
                            Layout.fillWidth: true
                            spacing: 6

                            Repeater {
                                model: [
                                    {
                                        mode: "fill",
                                        icon: "crop_free",
                                        label: "Fill"
                                    },
                                    {
                                        mode: "fit",
                                        icon: "fit_screen",
                                        label: "Fit"
                                    },
                                    {
                                        mode: "center",
                                        icon: "center_focus_strong",
                                        label: "Center"
                                    },
                                    {
                                        mode: "stretch",
                                        icon: "open_in_full",
                                        label: "Stretch"
                                    },
                                    {
                                        mode: "tile",
                                        icon: "grid_view",
                                        label: "Tile"
                                    }
                                ]

                                Rectangle {
                                    width: 68
                                    height: 32
                                    radius: 16
                                    color: Service.WallpaperService.fitMode === modelData.mode ? M3Theme.m3Primary : (fitMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainer)

                                    Row {
                                        anchors.centerIn: parent
                                        spacing: 4

                                        Text {
                                            text: modelData.icon
                                            font.family: "Material Symbols Outlined"
                                            font.pixelSize: 14
                                            color: Service.WallpaperService.fitMode === modelData.mode ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                                            anchors.verticalCenter: parent.verticalCenter
                                        }

                                        Text {
                                            text: modelData.label
                                            font.family: M3Theme.fontFamily
                                            font.pixelSize: 11
                                            color: Service.WallpaperService.fitMode === modelData.mode ? M3Theme.m3OnPrimary : M3Theme.m3OnSurface
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }

                                    MouseArea {
                                        id: fitMA
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Service.WallpaperService.setFitMode(modelData.mode)
                                    }
                                }
                            }
                        }
                    }
                }

                // ========================================
                // Main Content Area
                // ========================================
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: 20
                    spacing: 16

                    // Top bar with path and navigation
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        // Back button
                        Rectangle {
                            width: 40
                            height: 40
                            radius: 20
                            color: backMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: "arrow_back"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 22
                                color: M3Theme.m3OnSurface
                            }

                            MouseArea {
                                id: backMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: wallpaperPicker.navigateUp()
                            }
                        }

                        // Path breadcrumb
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 40
                            color: M3Theme.m3SurfaceContainerHigh
                            radius: 12

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 4

                                Text {
                                    text: "folder"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 18
                                    color: M3Theme.m3OnSurfaceVariant
                                }

                                Text {
                                    text: wallpaperPicker.currentPath
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 13
                                    color: M3Theme.m3OnSurface
                                    elide: Text.ElideMiddle
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: wallpaperPicker.imageFiles.length + " images"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 12
                                    color: M3Theme.m3OnSurfaceVariant
                                }
                            }
                        }

                        // Close button
                        Rectangle {
                            width: 40
                            height: 40
                            radius: 20
                            color: closeMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: "close"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 22
                                color: M3Theme.m3OnSurface
                            }

                            MouseArea {
                                id: closeMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    wallpaperPicker.cancelled();
                                    wallpaperPicker.close();
                                }
                            }
                        }
                    }

                    // Main content split - Grid and Preview
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 16

                        // Image Grid
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            color: M3Theme.m3SurfaceContainerHigh
                            radius: 20
                            clip: true

                            // Loading indicator
                            Rectangle {
                                anchors.fill: parent
                                color: M3Theme.m3SurfaceContainerHigh
                                visible: wallpaperPicker.isLoading
                                z: 10

                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: 12

                                    Text {
                                        text: "hourglass_empty"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 48
                                        color: M3Theme.m3OnSurfaceVariant
                                        Layout.alignment: Qt.AlignHCenter

                                        RotationAnimation on rotation {
                                            from: 0
                                            to: 360
                                            duration: 2000
                                            loops: Animation.Infinite
                                            running: wallpaperPicker.isLoading
                                        }
                                    }

                                    Text {
                                        text: "Loading images..."
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 14
                                        color: M3Theme.m3OnSurfaceVariant
                                        Layout.alignment: Qt.AlignHCenter
                                    }
                                }
                            }

                            // Empty state
                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 12
                                visible: !wallpaperPicker.isLoading && wallpaperPicker.imageFiles.length === 0

                                Text {
                                    text: "image_not_supported"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 64
                                    color: M3Theme.m3OnSurfaceVariant
                                    opacity: 0.5
                                    Layout.alignment: Qt.AlignHCenter
                                }

                                Text {
                                    text: "No images found"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 16
                                    color: M3Theme.m3OnSurfaceVariant
                                    Layout.alignment: Qt.AlignHCenter
                                }

                                Text {
                                    text: "Try a different folder"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 13
                                    color: M3Theme.m3OnSurfaceVariant
                                    opacity: 0.7
                                    Layout.alignment: Qt.AlignHCenter
                                }
                            }

                            // Image grid
                            GridView {
                                id: imageGrid
                                anchors.fill: parent
                                anchors.margins: 8
                                cellWidth: 180
                                cellHeight: 130
                                clip: true
                                model: wallpaperPicker.imageFiles
                                visible: !wallpaperPicker.isLoading && wallpaperPicker.imageFiles.length > 0

                                delegate: Item {
                                    width: imageGrid.cellWidth
                                    height: imageGrid.cellHeight

                                    Rectangle {
                                        id: imageCard
                                        anchors.fill: parent
                                        anchors.margins: 4
                                        radius: 12
                                        color: M3Theme.m3SurfaceContainerHighest
                                        clip: true

                                        property bool isSelected: wallpaperPicker.selectedImage === modelData
                                        property bool isHovered: imageMA.containsMouse

                                        border.width: isSelected ? 3 : 0
                                        border.color: M3Theme.m3Primary

                                        Image {
                                            anchors.fill: parent
                                            anchors.margins: isSelected ? 3 : 0
                                            source: "file://" + modelData
                                            fillMode: Image.PreserveAspectCrop
                                            asynchronous: true
                                            sourceSize.width: 360
                                            sourceSize.height: 260

                                            // Loading placeholder
                                            Rectangle {
                                                anchors.fill: parent
                                                color: M3Theme.m3SurfaceContainerHighest
                                                visible: parent.status === Image.Loading

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "image"
                                                    font.family: "Material Symbols Outlined"
                                                    font.pixelSize: 24
                                                    color: M3Theme.m3OnSurfaceVariant
                                                    opacity: 0.5
                                                }
                                            }
                                        }

                                        // Hover overlay
                                        Rectangle {
                                            anchors.fill: parent
                                            color: "black"
                                            opacity: imageCard.isHovered && !imageCard.isSelected ? 0.2 : 0
                                            Behavior on opacity {
                                                NumberAnimation {
                                                    duration: M3Theme.animNormal
                                                }
                                            }
                                        }

                                        // Selection checkmark
                                        Rectangle {
                                            anchors.top: parent.top
                                            anchors.right: parent.right
                                            anchors.margins: 6
                                            width: 24
                                            height: 24
                                            radius: 12
                                            color: M3Theme.m3Primary
                                            visible: imageCard.isSelected

                                            Text {
                                                anchors.centerIn: parent
                                                text: "check"
                                                font.family: "Material Symbols Outlined"
                                                font.pixelSize: 16
                                                color: M3Theme.m3OnPrimary
                                            }
                                        }

                                        // Filename tooltip on hover
                                        Rectangle {
                                            anchors.bottom: parent.bottom
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            height: 28
                                            color: Qt.rgba(0, 0, 0, 0.7)
                                            visible: imageCard.isHovered
                                            radius: 12

                                            // Top corners should be square
                                            Rectangle {
                                                anchors.top: parent.top
                                                anchors.left: parent.left
                                                anchors.right: parent.right
                                                height: 12
                                                color: parent.color
                                            }

                                            Text {
                                                anchors.fill: parent
                                                anchors.leftMargin: 8
                                                anchors.rightMargin: 8
                                                text: wallpaperPicker.getFileName(modelData)
                                                font.family: M3Theme.fontFamily
                                                font.pixelSize: 11
                                                color: "white"
                                                elide: Text.ElideMiddle
                                                verticalAlignment: Text.AlignVCenter
                                            }
                                        }

                                        MouseArea {
                                            id: imageMA
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: wallpaperPicker.selectImage(modelData)
                                            onDoubleClicked: {
                                                wallpaperPicker.selectImage(modelData);
                                                wallpaperPicker.applyWallpaper();
                                            }
                                        }

                                        Behavior on border.width {
                                            NumberAnimation {
                                                duration: M3Theme.animNormal
                                            }
                                        }
                                    }
                                }

                                ScrollBar.vertical: ScrollBar {
                                    policy: ScrollBar.AsNeeded
                                    contentItem: Rectangle {
                                        implicitWidth: 6
                                        radius: 3
                                        color: M3Theme.m3OnSurfaceVariant
                                        opacity: parent.active ? 0.7 : 0.3
                                    }
                                }
                            }
                        }

                        // Preview Panel
                        Rectangle {
                            Layout.preferredWidth: 240
                            Layout.fillHeight: true
                            color: M3Theme.m3SurfaceContainerHigh
                            radius: 20
                            clip: true

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 16
                                spacing: 12

                                Text {
                                    text: "PREVIEW"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                    font.letterSpacing: 0.5
                                    color: M3Theme.m3OnSurfaceVariant
                                }

                                // Preview image
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 140
                                    radius: 14
                                    color: M3Theme.m3SurfaceContainerHighest
                                    clip: true

                                    Image {
                                        anchors.fill: parent
                                        source: wallpaperPicker.previewImage ? "file://" + wallpaperPicker.previewImage : ""
                                        fillMode: Image.PreserveAspectCrop
                                        visible: wallpaperPicker.previewImage !== ""
                                    }

                                    // Placeholder
                                    ColumnLayout {
                                        anchors.centerIn: parent
                                        spacing: 8
                                        visible: wallpaperPicker.previewImage === ""

                                        Text {
                                            text: "image"
                                            font.family: "Material Symbols Outlined"
                                            font.pixelSize: 40
                                            color: M3Theme.m3OnSurfaceVariant
                                            opacity: 0.5
                                            Layout.alignment: Qt.AlignHCenter
                                        }

                                        Text {
                                            text: "Select an image"
                                            font.family: M3Theme.fontFamily
                                            font.pixelSize: 12
                                            color: M3Theme.m3OnSurfaceVariant
                                            Layout.alignment: Qt.AlignHCenter
                                        }
                                    }
                                }

                                // Image info
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 6
                                    visible: wallpaperPicker.selectedImage !== ""

                                    Text {
                                        text: wallpaperPicker.getFileName(wallpaperPicker.selectedImage)
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 14
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnSurface
                                        elide: Text.ElideMiddle
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        text: wallpaperPicker.selectedImage
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 11
                                        color: M3Theme.m3OnSurfaceVariant
                                        elide: Text.ElideMiddle
                                        Layout.fillWidth: true
                                        wrapMode: Text.WrapAnywhere
                                        maximumLineCount: 2
                                    }
                                }

                                Item {
                                    Layout.fillHeight: true
                                }

                                // Transition selector (for swww)
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    visible: Service.WallpaperService.swwwAvailable

                                    Text {
                                        text: "TRANSITION"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Font.DemiBold
                                        font.letterSpacing: 0.5
                                        color: M3Theme.m3OnSurfaceVariant
                                    }

                                    Flow {
                                        Layout.fillWidth: true
                                        spacing: 6

                                        Repeater {
                                            model: [
                                                {
                                                    type: "fade",
                                                    label: "Fade"
                                                },
                                                {
                                                    type: "wipe",
                                                    label: "Wipe"
                                                },
                                                {
                                                    type: "grow",
                                                    label: "Grow"
                                                },
                                                {
                                                    type: "wave",
                                                    label: "Wave"
                                                },
                                                {
                                                    type: "simple",
                                                    label: "None"
                                                }
                                            ]

                                            Rectangle {
                                                width: 52
                                                height: 28
                                                radius: 14
                                                color: Service.WallpaperService.transitionType === modelData.type ? M3Theme.m3Primary : (transMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainer)

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: modelData.label
                                                    font.family: M3Theme.fontFamily
                                                    font.pixelSize: 11
                                                    color: Service.WallpaperService.transitionType === modelData.type ? M3Theme.m3OnPrimary : M3Theme.m3OnSurface
                                                }

                                                MouseArea {
                                                    id: transMA
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: Service.WallpaperService.setTransitionType(modelData.type)
                                                }
                                            }
                                        }
                                    }
                                }

                                // Action buttons
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 12

                                    // Cancel button
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 44
                                        radius: 22
                                        color: cancelBtnMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
                                        border.width: 1
                                        border.color: M3Theme.m3Outline

                                        Text {
                                            anchors.centerIn: parent
                                            text: "Cancel"
                                            font.family: M3Theme.fontFamily
                                            font.pixelSize: 14
                                            font.weight: Font.Medium
                                            color: M3Theme.m3Primary
                                        }

                                        MouseArea {
                                            id: cancelBtnMA
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                wallpaperPicker.cancelled();
                                                wallpaperPicker.close();
                                            }
                                        }
                                    }

                                    // Apply button
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 44
                                        radius: 22
                                        color: wallpaperPicker.selectedImage !== "" ? (applyBtnMA.containsMouse ? Qt.lighter(M3Theme.m3Primary, 1.1) : M3Theme.m3Primary) : M3Theme.m3SurfaceContainerHighest

                                        Row {
                                            anchors.centerIn: parent
                                            spacing: 8

                                            Text {
                                                text: "check"
                                                font.family: "Material Symbols Outlined"
                                                font.pixelSize: 18
                                                color: wallpaperPicker.selectedImage !== "" ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                                                anchors.verticalCenter: parent.verticalCenter
                                            }

                                            Text {
                                                text: "Apply"
                                                font.family: M3Theme.fontFamily
                                                font.pixelSize: 14
                                                font.weight: Font.Medium
                                                color: wallpaperPicker.selectedImage !== "" ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                                                anchors.verticalCenter: parent.verticalCenter
                                            }
                                        }

                                        MouseArea {
                                            id: applyBtnMA
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: wallpaperPicker.selectedImage !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
                                            onClicked: {
                                                if (wallpaperPicker.selectedImage !== "") {
                                                    wallpaperPicker.applyWallpaper();
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
