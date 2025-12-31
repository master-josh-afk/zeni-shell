import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import "../../theme"
import "../../../service" as Service

// Material 3 Wallpaper Picker - Right Side Panel
PanelWindow {
    id: picker

    property bool isOpen: false
    property string homePath: Quickshell.env("HOME") || "/home"
    property string userWallpaperPath: (homePath + "/Pictures/Wallpapers")
    property var wallpaperPaths: [userWallpaperPath]
    property var imageExtensions: [".png", ".jpg", ".jpeg", ".webp", ".bmp"]
    property var wallpapers: []
    property int selectedIndex: 0
    property bool isLoading: false
    property string currentWallpaper: Service.WallpaperService.wallpaperPath || ""
    property string mode: "local" // "local" or "wallhaven"

    // Wallhaven specific
    property bool wallhavenLoading: Service.WallhavenService.fetching
    property var wallhavenResults: Service.WallhavenService.currentResults
    property int wallhavenPage: Service.WallhavenService.currentPage
    property string wallhavenQuery: ""
    
    // Local search
    property string localSearchQuery: ""
    property var filteredWallpapers: {
        if (localSearchQuery === "") return wallpapers;
        const query = localSearchQuery.toLowerCase();
        return wallpapers.filter(path => {
            const filename = path.split("/").pop().toLowerCase();
            return filename.includes(query);
        });
    }
    
    // Fit mode selector state
    property bool showFitSelector: false

    // Single column vertical scroll
    property int itemWidth: 340
    property int itemHeight: 200
    property int itemSpacing: 12
    
    // Wallpaper fit mode options
    property var fitModeOptions: [
        { id: "fill", label: "Fill", icon: "crop_free" },
        { id: "fit", label: "Fit", icon: "fit_screen" },
        { id: "stretch", label: "Stretch", icon: "open_in_full" },
        { id: "center", label: "Center", icon: "center_focus_strong" },
        { id: "tile", label: "Tile", icon: "grid_view" }
    ]

    // Don't hide immediately - wait for close animation
    visible: isOpen || closeAnimation.running

    // Full screen for scrim
    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }

    color: "transparent"

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // ========================================
    // Functions
    // ========================================
    function open() {
        selectedIndex = 0;
        localSearchQuery = "";
        showFitSelector = false;
        loadWallpapers();
        isOpen = true;
        keyHandler.forceActiveFocus();
    }

    function close() {
        closeAnimation.start();
    }

    // Close animation
    SequentialAnimation {
        id: closeAnimation
        
        ParallelAnimation {
            NumberAnimation {
                target: panel
                property: "opacity"
                to: 0
                duration: M3Theme.animMedium
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                target: panelTranslate
                property: "x"
                to: panel.width + 20
                duration: M3Theme.animMedium
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                target: scrim
                property: "opacity"
                to: 0
                duration: M3Theme.animMedium
                easing.type: Easing.InCubic
            }
        }
        
        ScriptAction {
            script: picker.isOpen = false
        }
    }

    function toggle() {
        if (isOpen)
            close();
        else
            open();
    }

    function moveSelection(delta: int) {
        if (filteredWallpapers.length === 0)
            return;
        selectedIndex = Math.max(0, Math.min(filteredWallpapers.length - 1, selectedIndex + delta));
        scrollToSelected();
    }

    function scrollToSelected() {
        if (wallpaperList.count > 0) {
            wallpaperList.positionViewAtIndex(selectedIndex, ListView.Contain);
        }
    }

    function applySelected() {
        if (filteredWallpapers.length > 0 && selectedIndex < filteredWallpapers.length) {
            const path = filteredWallpapers[selectedIndex];
            Service.WallpaperService.setWallpaper(path);
            currentWallpaper = path;
            close();
        }
    }

    function findCurrentWallpaper() {
        if (currentWallpaper === "")
            return;
        for (let i = 0; i < wallpapers.length; i++) {
            if (wallpapers[i] === currentWallpaper) {
                selectedIndex = i;
                scrollToSelected();
                break;
            }
        }
    }

    function isImage(filename: string): bool {
        const lower = filename.toLowerCase();
        return imageExtensions.some(ext => lower.endsWith(ext));
    }

    function loadWallpapers() {
        isLoading = true;
        wallpapers = [];
        findProcess.pathIndex = 0;
        findProcess.foundWallpapers = [];
        startNextSearch();
    }

    function startNextSearch() {
        if (findProcess.pathIndex >= wallpaperPaths.length) {
            findProcess.foundWallpapers.sort((a, b) => {
                const nameA = a.split("/").pop().toLowerCase();
                const nameB = b.split("/").pop().toLowerCase();
                return nameA.localeCompare(nameB);
            });
            wallpapers = findProcess.foundWallpapers;
            isLoading = false;
            findCurrentWallpaper();
            keyHandler.forceActiveFocus();
            return;
        }

        const searchPath = wallpaperPaths[findProcess.pathIndex];
        findProcess.command = ["find", searchPath, "-maxdepth", "2", "-type", "f", "(", "-iname", "*.png", "-o", "-iname", "*.jpg", "-o", "-iname", "*.jpeg", "-o", "-iname", "*.webp", ")"];
        findProcess.running = true;
    }

    // ========================================
    // Find Process
    // ========================================
    Process {
        id: findProcess
        property int pathIndex: 0
        property var foundWallpapers: []

        stdout: SplitParser {
            onRead: data => {
                const path = data.trim();
                if (path !== "" && !path.includes("/.") && picker.isImage(path)) {
                    if (!findProcess.foundWallpapers.includes(path)) {
                        findProcess.foundWallpapers.push(path);
                    }
                }
            }
        }

        onExited: {
            findProcess.pathIndex++;
            picker.startNextSearch();
        }
    }

    // ========================================
    // Keyboard Handler
    // ========================================
    Item {
        id: keyHandler
        focus: true

        Keys.onPressed: function (event) {
            switch (event.key) {
            case Qt.Key_Escape:
                picker.close();
                event.accepted = true;
                break;
            case Qt.Key_Up:
            case Qt.Key_K:
                picker.moveSelection(-1);
                event.accepted = true;
                break;
            case Qt.Key_Down:
            case Qt.Key_J:
                picker.moveSelection(1);
                event.accepted = true;
                break;
            case Qt.Key_Home:
                picker.selectedIndex = 0;
                picker.scrollToSelected();
                event.accepted = true;
                break;
            case Qt.Key_End:
                if (picker.filteredWallpapers.length > 0) {
                    picker.selectedIndex = picker.filteredWallpapers.length - 1;
                    picker.scrollToSelected();
                }
                event.accepted = true;
                break;
            case Qt.Key_Return:
            case Qt.Key_Enter:
            case Qt.Key_Space:
                picker.applySelected();
                event.accepted = true;
                break;
            }
        }
    }

    // ========================================
    // Background Scrim
    // ========================================
    Rectangle {
        id: scrim
        anchors.fill: parent
        color: "#000000"
        opacity: 0

        Behavior on opacity {
            enabled: !closeAnimation.running
            NumberAnimation {
                duration: M3Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: picker.close()
        }
    }

    // Handle scrim opacity based on isOpen state
    onIsOpenChanged: {
        if (isOpen && !closeAnimation.running) {
            scrim.opacity = 0.5;
        }
    }

    // ========================================
    // Right Side Panel
    // ========================================
    Rectangle {
        id: panel
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        anchors.rightMargin: 8

        width: 420

        color: M3Theme.m3SurfaceContainer
        radius: 28

        border.color: M3Theme.m3OutlineVariant
        border.width: 1

        // Slide in from right
        transform: Translate {
            id: panelTranslate
            x: picker.isOpen && !closeAnimation.running ? 0 : panel.width + 20

            Behavior on x {
                enabled: !closeAnimation.running
                NumberAnimation {
                    duration: M3Theme.animVerySlow
                    easing.type: Easing.OutCubic
                }
            }
        }

        opacity: picker.isOpen && !closeAnimation.running ? 1 : 0

        Behavior on opacity {
            enabled: !closeAnimation.running
            NumberAnimation {
                duration: M3Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

// Header / Tabs
RowLayout {
    Layout.fillWidth: true
    Layout.preferredHeight: 48  // Add explicit height
    Layout.maximumHeight: 48     // Prevent expansion
    spacing: 8

    // Local Tab
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.maximumHeight: 48  // Also constrain children
        radius: 18
        color: picker.mode === "local" ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainerHigh
        
        Text {
            anchors.centerIn: parent
            text: "Local (" + picker.filteredWallpapers.length + ")"
            font.family: M3Theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.Medium
            color: picker.mode === "local" ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
        }
        
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: picker.mode = "local"
        }
    }

    // Wallhaven Tab
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.maximumHeight: 48  // Also constrain children
        radius: 18
        color: picker.mode === "wallhaven" ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainerHigh
        
        Text {
            anchors.centerIn: parent
            text: "Wallhaven"
            font.family: M3Theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.Medium
            color: picker.mode === "wallhaven" ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
        }
        
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                picker.mode = "wallhaven"
                if (Service.WallhavenService.currentResults.length === 0) {
                    Service.WallhavenService.search("", 1);
                }
            }
        }
    }
}

            // Search + Fit Mode Toggle Container
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: picker.mode === "local" ? 40 : 0
                visible: picker.mode === "local"
                clip: true
                
                // Search Bar (slides out when fit selector shown)
                Rectangle {
                    id: localSearchBar
                    anchors.left: parent.left
                    anchors.right: fitToggleBtn.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    height: 40
                    radius: 20
                    color: M3Theme.m3SurfaceContainerHigh
                    visible: picker.mode === "local"
                    
                    opacity: picker.showFitSelector ? 0 : 1
                    transform: Translate { x: picker.showFitSelector ? -50 : 0 }
                    
                    Behavior on opacity { NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic } }
                    Behavior on transform { NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic } }
                    
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 8
                        
                        Text {
                            text: "search"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 20
                            color: M3Theme.m3OnSurfaceVariant
                        }
                        
                        TextInput {
                            id: localSearchInput
                            Layout.fillWidth: true
                            text: picker.localSearchQuery
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            color: M3Theme.m3OnSurface
                            verticalAlignment: TextInput.AlignVCenter
                            clip: true
                            onTextChanged: picker.localSearchQuery = text
                            
                            Text {
                                anchors.fill: parent
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Search wallpapers..."
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 14
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: 0.5
                                visible: localSearchInput.text === "" && !localSearchInput.activeFocus
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                        
                        // Clear button
                        Text {
                            text: "close"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: M3Theme.m3OnSurfaceVariant
                            visible: picker.localSearchQuery !== ""
                            
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -4
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    picker.localSearchQuery = "";
                                    localSearchInput.text = "";
                                }
                            }
                        }
                    }
                }
                
                // Fit Mode Selector (slides in from right)
                Rectangle {
                    id: fitSelectorContainer
                    anchors.left: parent.left
                    anchors.right: fitToggleBtn.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    height: 40
                    radius: 20
                    color: M3Theme.m3SurfaceContainerHigh
                    visible: picker.mode === "local"
                    
                    opacity: picker.showFitSelector ? 1 : 0
                    transform: Translate { x: picker.showFitSelector ? 0 : 50 }
                    
                    Behavior on opacity { NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic } }
                    Behavior on transform { NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic } }
                    
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        spacing: 4
                        
                        Repeater {
                            model: picker.fitModeOptions
                            
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.margins: 4
                                radius: 14
                                color: Service.WallpaperService.fitMode === modelData.id ? M3Theme.m3PrimaryContainer : (fitItemMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent")
                                
                                Behavior on color { ColorAnimation { duration: M3Theme.animFast } }
                                
                                Column {
                                    anchors.centerIn: parent
                                    spacing: 1
                                    
                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: modelData.icon
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 16
                                        color: Service.WallpaperService.fitMode === modelData.id ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                                    }
                                    
                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: modelData.label
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 8
                                        font.weight: Service.WallpaperService.fitMode === modelData.id ? Font.Medium : Font.Normal
                                        color: Service.WallpaperService.fitMode === modelData.id ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                                    }
                                }
                                
                                MouseArea {
                                    id: fitItemMA
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        Service.WallpaperService.setFitMode(modelData.id);
                                        // Auto close after selection
                                        fitCloseTimer.start();
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Fit Toggle Button (always visible)
                Rectangle {
                    id: fitToggleBtn
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 40
                    height: 40
                    radius: 20
                    color: picker.showFitSelector ? M3Theme.m3PrimaryContainer : (fitToggleMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh)
                    visible: picker.mode === "local"
                    
                    Behavior on color { ColorAnimation { duration: M3Theme.animFast } }
                    
                    Text {
                        id: fitToggleIcon
                        anchors.centerIn: parent
                        text: picker.showFitSelector ? "close" : "aspect_ratio"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: picker.showFitSelector ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                        
                        scale: 1.0
                        Behavior on text { 
                            SequentialAnimation {
                                NumberAnimation { target: fitToggleIcon; property: "scale"; to: 0.8; duration: 100 }
                                PropertyAction { }
                                NumberAnimation { target: fitToggleIcon; property: "scale"; to: 1.0; duration: 100 }
                            }
                        }
                    }
                    
                    MouseArea {
                        id: fitToggleMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: picker.showFitSelector = !picker.showFitSelector
                    }
                }
                
                // Timer to auto-close fit selector
                Timer {
                    id: fitCloseTimer
                    interval: 400
                    onTriggered: picker.showFitSelector = false
                }
            }

            // Wallhaven Search Bar
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                radius: 20
                color: M3Theme.m3SurfaceContainerHigh
                visible: picker.mode === "wallhaven"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 8

                    Text {
                        text: "search"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    TextInput {
                        Layout.fillWidth: true
                        text: picker.wallhavenQuery
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        color: M3Theme.m3OnSurface
                        verticalAlignment: TextInput.AlignVCenter
                        onAccepted: {
                            picker.wallhavenQuery = text;
                            Service.WallhavenService.search(text, 1);
                        }
                    }
                    
                    // Clear/Refresh
                    Text {
                        text: "refresh"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                        
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Service.WallhavenService.search(picker.wallhavenQuery, 1)
                        }
                    }
                }
            }

            // ========================================
            // Wallpaper List Container
            // ========================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: M3Theme.m3SurfaceContainerHigh
                radius: 20
                clip: true

                // Loading state
                ColumnLayout {
                    anchors.centerIn: parent
                    visible: picker.mode === "local" && picker.isLoading
                    spacing: 12

                    BusyIndicator {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 48
                        Layout.preferredHeight: 48
                        running: picker.isLoading
                        palette.dark: M3Theme.m3Primary
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Scanning for wallpapers..."
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }

                // Empty state
                ColumnLayout {
                    anchors.centerIn: parent
                    visible: picker.mode === "local" && !picker.isLoading && picker.filteredWallpapers.length === 0
                    spacing: 12

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: picker.localSearchQuery !== "" ? "search_off" : "image_not_supported"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 48
                        color: M3Theme.m3OnSurfaceVariant
                        opacity: 0.4
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: picker.localSearchQuery !== "" ? "No matches found" : "No wallpapers found"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: picker.localSearchQuery !== "" ? "Try a different search term" : "Add images to\n~/Pictures/Wallpapers"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                        opacity: 0.6
                        horizontalAlignment: Text.AlignHCenter
                    }
                }

                // Local Vertical list
                ListView {
                    id: wallpaperList
                    anchors.fill: parent
                    anchors.margins: 12
                    visible: picker.mode === "local" && !picker.isLoading && picker.filteredWallpapers.length > 0
                    
                    spacing: picker.itemSpacing
                    clip: true

                    model: picker.filteredWallpapers
                    currentIndex: picker.selectedIndex

                    boundsBehavior: Flickable.StopAtBounds
                    flickDeceleration: 800
                    maximumFlickVelocity: 2500
                    synchronousDrag: true

                    // Smooth content Y animation
                    Behavior on contentY {
                        NumberAnimation {
                            duration: M3Theme.animFast
                            easing.type: Easing.OutQuad
                        }
                    }

                    // Smooth wheel scrolling
                    WheelHandler {
                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                        onWheel: function(event) {
                            var delta = -event.angleDelta.y;
                            var newY = wallpaperList.contentY + delta;
                            newY = Math.max(0, Math.min(newY, wallpaperList.contentHeight - wallpaperList.height));
                            wallpaperList.contentY = newY;
                        }
                    }

                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded
                        contentItem: Rectangle {
                            implicitWidth: 6
                            radius: 3
                            color: M3Theme.m3OnSurfaceVariant
                            opacity: 0.4
                        }
                    }

                    delegate: Item {
                        id: delegateRoot
                        width: wallpaperList.width - 24
                        height: picker.itemHeight

                        required property int index
                        required property string modelData

                        property bool isSelected: index === picker.selectedIndex
                        property bool isCurrent: modelData === picker.currentWallpaper
                        property bool isHovered: cardMA.containsMouse

                        // Card
                        Rectangle {
                            id: card
                            anchors.fill: parent
                            radius: 16
                            color: M3Theme.m3SurfaceContainerHighest
                            clip: true

                            border.color: delegateRoot.isSelected ? M3Theme.m3Primary : (delegateRoot.isCurrent ? M3Theme.m3Tertiary : "transparent")
                            border.width: delegateRoot.isSelected ? 3 : (delegateRoot.isCurrent ? 2 : 0)

                            scale: delegateRoot.isSelected ? 1.02 : 1.0
                            opacity: delegateRoot.isSelected ? 1.0 : (delegateRoot.isHovered ? 0.95 : 0.85)

                            Behavior on scale { NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic } }
                            Behavior on opacity { NumberAnimation { duration: M3Theme.animNormal; easing.type: Easing.OutCubic } }
                            Behavior on border.color { ColorAnimation { duration: M3Theme.animNormal } }
                            Behavior on border.width { NumberAnimation { duration: M3Theme.animNormal } }

                            // Loading placeholder background
                            Rectangle {
                                anchors.fill: parent
                                color: M3Theme.m3SurfaceContainer
                                radius: 16
                                Text {
                                    anchors.centerIn: parent
                                    text: "image"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 40
                                    color: M3Theme.m3OnSurfaceVariant
                                    opacity: 0.3
                                }
                            }

                            // Wallpaper image
                            Image {
                                id: wallpaperImage
                                anchors.fill: parent
                                source: "file://" + delegateRoot.modelData
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: true
                                smooth: false
                                mipmap: true
                                sourceSize.width: 400
                                sourceSize.height: 250
                                opacity: status === Image.Ready ? 1 : 0
                                Behavior on opacity { NumberAnimation { duration: M3Theme.animNormal } }
                            }

                            // Current indicator badge
                            Rectangle {
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: 12
                                width: 32
                                height: 32
                                radius: 16
                                color: M3Theme.m3TertiaryContainer
                                visible: delegateRoot.isCurrent
                                Text {
                                    anchors.centerIn: parent
                                    text: "check"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 18
                                    color: M3Theme.m3OnTertiaryContainer
                                }
                            }

                            // Selection indicator
                            Rectangle {
                                anchors.top: parent.top
                                anchors.left: parent.left
                                anchors.margins: 12
                                width: 32
                                height: 32
                                radius: 16
                                color: M3Theme.m3PrimaryContainer
                                visible: delegateRoot.isSelected
                                Text {
                                    anchors.centerIn: parent
                                    text: "arrow_forward"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 18
                                    color: M3Theme.m3OnPrimaryContainer
                                }
                            }

                            // Bottom gradient overlay
                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 60
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: "transparent" }
                                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.75) }
                                }
                                Text {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.margins: 12
                                    text: delegateRoot.modelData.split("/").pop()
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 13
                                    font.weight: Font.Medium
                                    color: "white"
                                    elide: Text.ElideMiddle
                                }
                            }

                            MouseArea {
                                id: cardMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    picker.selectedIndex = delegateRoot.index;
                                    keyHandler.forceActiveFocus();
                                }
                                onDoubleClicked: {
                                    picker.selectedIndex = delegateRoot.index;
                                    picker.applySelected();
                                }
                            }
                        }
                        onIsSelectedChanged: {
                            if (isSelected) wallpaperList.positionViewAtIndex(index, ListView.Contain);
                        }
                    }
                }

                // Wallhaven List
                ListView {
                    id: wallhavenList
                    anchors.fill: parent
                    anchors.margins: 12
                    visible: picker.mode === "wallhaven" && !picker.wallhavenLoading && picker.wallhavenResults.length > 0
                    
                    spacing: 12
                    clip: true
                    model: picker.wallhavenResults

                    boundsBehavior: Flickable.StopAtBounds
                    flickDeceleration: 800
                    maximumFlickVelocity: 2500
                    synchronousDrag: true

                    // Smooth content Y animation
                    Behavior on contentY {
                        NumberAnimation {
                            duration: M3Theme.animFast
                            easing.type: Easing.OutQuad
                        }
                    }

                    // Smooth wheel scrolling
                    WheelHandler {
                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                        onWheel: function(event) {
                            var delta = -event.angleDelta.y;
                            var newY = wallhavenList.contentY + delta;
                            newY = Math.max(0, Math.min(newY, wallhavenList.contentHeight - wallhavenList.height));
                            wallhavenList.contentY = newY;
                        }
                    }
                    
                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded
                        contentItem: Rectangle {
                            implicitWidth: 6
                            radius: 3
                            color: M3Theme.m3OnSurfaceVariant
                            opacity: 0.4
                        }
                    }

                    delegate: Item {
                        width: wallhavenList.width - 12
                        height: 200
                        
                        property var item: modelData
                        property bool isHovered: whMA.containsMouse

                        Rectangle {
                            anchors.fill: parent
                            color: M3Theme.m3SurfaceContainerHighest
                            radius: 16
                            clip: true
                            
                            // Image
                            Image {
                                anchors.fill: parent
                                source: Service.WallhavenService.getThumbnailUrl(item, "large")
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                            
                            // Overlay
                            Rectangle {
                                anchors.fill: parent
                                color: "black"
                                opacity: isHovered ? 0.3 : 0
                                Behavior on opacity { NumberAnimation { duration: M3Theme.animNormal } }
                            }
                            
                            // Gradient
                            Rectangle {
                                anchors.fill: parent
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: "transparent" }
                                    GradientStop { position: 1.0; color: "black" }
                                }
                                opacity: 0.6
                            }
                            
                            // Info
                            ColumnLayout {
                                anchors.bottom: parent.bottom
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.margins: 12
                                spacing: 2
                                
                                Text {
                                    text: item.resolution || ""
                                    color: "white"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 12
                                }
                                
                                Text {
                                    text: (item.file_size / 1024 / 1024).toFixed(1) + " MB"
                                    color: "white"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 11
                                    opacity: 0.8
                                }
                            }
                            
                            // Download Button
                            Rectangle {
                                anchors.centerIn: parent
                                width: 48
                                height: 48
                                radius: 24
                                color: M3Theme.m3Primary
                                visible: isHovered
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: "download"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 24
                                    color: M3Theme.m3OnPrimary
                                }
                            }
                            
                            MouseArea {
                                id: whMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    // Download and apply
                                    Service.WallhavenService.downloadWallpaper(item, picker.userWallpaperPath, (success, path) => {
                                        if (success) {
                                            Service.WallpaperService.setWallpaper(path);
                                            picker.currentWallpaper = path;
                                            picker.loadWallpapers(); // Refresh local list
                                            picker.close();
                                        }
                                    });
                                }
                            }
                        }
                    }

                    // Pagination Footer (at end of list)
                    footer: Item {
                        width: wallhavenList.width
                        height: 60
                        visible: picker.wallhavenResults.length > 0
                        
                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 16
                            
                            Rectangle {
                                width: 36
                                height: 36
                                radius: 18
                                color: M3Theme.m3SurfaceContainerHighest
                                Text { anchors.centerIn: parent; text: "arrow_back"; font.family: "Material Symbols Outlined"; color: M3Theme.m3OnSurface }
                                MouseArea {
                                    anchors.fill: parent; onClicked: Service.WallhavenService.previousPage()
                                }
                                visible: Service.WallhavenService.currentPage > 1
                            }
                            
                            Text {
                                text: "Page " + Service.WallhavenService.currentPage
                                color: M3Theme.m3OnSurface
                                font.family: M3Theme.fontFamily
                            }
                            
                            Rectangle {
                                width: 36
                                height: 36
                                radius: 18
                                color: M3Theme.m3SurfaceContainerHighest
                                Text { anchors.centerIn: parent; text: "arrow_forward"; font.family: "Material Symbols Outlined"; color: M3Theme.m3OnSurface }
                                MouseArea {
                                    anchors.fill: parent; onClicked: Service.WallhavenService.nextPage()
                                }
                                visible: Service.WallhavenService.currentPage < Service.WallhavenService.lastPage
                            }
                        }
                    }
                }

                // Wallhaven Loading
                ColumnLayout {
                    anchors.centerIn: parent
                    visible: picker.mode === "wallhaven" && picker.wallhavenLoading
                    spacing: 12
                    // loading animation/icon
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "progress_activity"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 32
                        color: M3Theme.m3OnSurfaceVariant
                        rotation: 0
                        NumberAnimation on rotation {
                            from: 0
                            to: 360
                            duration: 1500
                            loops: Animation.Infinite
                            running: true
                        }
                    }
                    Text { text: "Loading Wallhaven..."; color: M3Theme.m3OnSurfaceVariant; font.family: M3Theme.fontFamily }
                }
            }

            // ========================================
            // Footer - Keyboard Hints
            // ========================================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                color: M3Theme.m3SurfaceContainerHigh
                radius: 20

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 8

                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 12

                        Row {
                            spacing: 4

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 6
                                color: M3Theme.m3SurfaceContainerHighest

                                Text {
                                    anchors.centerIn: parent
                                    text: "↵"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 12
                                    color: M3Theme.m3OnSurfaceVariant
                                }
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Apply"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 11
                                color: M3Theme.m3OnSurfaceVariant
                            }
                        }

                        Row {
                            spacing: 4

                            Rectangle {
                                width: 28
                                height: 24
                                radius: 6
                                color: M3Theme.m3SurfaceContainerHighest

                                Text {
                                    anchors.centerIn: parent
                                    text: "↑↓"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 11
                                    color: M3Theme.m3OnSurfaceVariant
                                }
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Navigate"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 11
                                color: M3Theme.m3OnSurfaceVariant
                            }
                        }

                        Row {
                            spacing: 4

                            Rectangle {
                                width: 32
                                height: 24
                                radius: 6
                                color: M3Theme.m3SurfaceContainerHighest

                                Text {
                                    anchors.centerIn: parent
                                    text: "Esc"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 10
                                    color: M3Theme.m3OnSurfaceVariant
                                }
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Close"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 11
                                color: M3Theme.m3OnSurfaceVariant
                            }
                        }
                    }
                }
            }
        }
    }
}