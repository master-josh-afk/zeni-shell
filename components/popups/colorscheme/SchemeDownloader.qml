import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../../theme"
import "../../../service" as Service

PanelWindow {
    id: root
    
    property var availableSchemes: []
    property bool fetching: false
    property bool downloading: false
    property string downloadError: ""
    property string downloadingScheme: ""

    readonly property string repoOwner: "master-josh-afk"
    readonly property string repoName: "colorschemes"
    readonly property string branch: "main"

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
        visible = true;
        fetchAvailableSchemes();
    }
    
    function close() {
        visible = false;
    }

    function fetchAvailableSchemes() {
        if (fetching) return;
        
        fetching = true;
        availableSchemes = [];
        downloadError = "";

        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                fetching = false;
                if (xhr.status === 200) {
                    try {
                        var response = JSON.parse(xhr.responseText);
                        if (Array.isArray(response)) {
                            var schemes = [];
                            for (var i = 0; i < response.length; i++) {
                                if (response[i].type === "dir") {
                                    schemes.push({
                                        "name": response[i].name,
                                        "path": response[i].path,
                                        "color": "#888888"
                                    });
                                }
                            }
                            availableSchemes = schemes;
                            console.log("[SchemeDownloader] Found", schemes.length, "schemes");
                            // Fetch colors for each scheme
                            root.fetchSchemeColors();
                        }
                    } catch (e) {
                        downloadError = "Failed to parse response";
                    }
                } else if (xhr.status === 403) {
                    downloadError = "Rate limit reached. Try again later.";
                } else {
                    downloadError = "Failed to fetch (HTTP " + xhr.status + ")";
                }
            }
        };

        xhr.open("GET", "https://api.github.com/repos/" + repoOwner + "/" + repoName + "/contents");
        xhr.send();
    }

    function isSchemeInstalled(schemeName) {
        for (var i = 0; i < Service.ColorSchemeService.schemes.length; i++) {
            if (Service.ColorSchemeService.getBasename(Service.ColorSchemeService.schemes[i]) === schemeName) {
                return true;
            }
        }
        return false;
    }
    
    function fetchSchemeColors() {
        for (var i = 0; i < availableSchemes.length; i++) {
            fetchSchemeColor(i);
        }
    }
    
    function fetchSchemeColor(index) {
        var scheme = availableSchemes[index];
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE && xhr.status === 200) {
                try {
                    var data = JSON.parse(xhr.responseText);
                    var color = "#888888";
                    if (data.dark && data.dark.mPrimary) {
                        color = data.dark.mPrimary;
                    } else if (data.mPrimary) {
                        color = data.mPrimary;
                    }
                    // Update the scheme color
                    var schemes = availableSchemes;
                    schemes[index].color = color;
                    availableSchemes = schemes.slice(); // Force update
                } catch (e) {}
            }
        };
        var url = "https://raw.githubusercontent.com/" + repoOwner + "/" + repoName + "/" + branch + "/" + scheme.path + "/" + scheme.name + ".json";
        xhr.open("GET", url);
        xhr.send();
    }

    function downloadScheme(scheme) {
        if (downloading) return;

        downloading = true;
        downloadingScheme = scheme.name;
        downloadError = "";

        console.log("[SchemeDownloader] Starting download for:", scheme.name);

        var xhr = new XMLHttpRequest();
        xhr.timeout = 15000; // 15 second timeout
        
        xhr.onreadystatechange = function() {
            console.log("[SchemeDownloader] State:", xhr.readyState, "Status:", xhr.status);
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    console.log("[SchemeDownloader] Download success, saving...");
                    saveScheme(scheme.name, xhr.responseText);
                } else {
                    console.log("[SchemeDownloader] Download failed:", xhr.status, xhr.statusText);
                    downloading = false;
                    downloadingScheme = "";
                    downloadError = "Failed: HTTP " + xhr.status;
                }
            }
        };
        
        xhr.ontimeout = function() {
            console.log("[SchemeDownloader] Request timed out");
            downloading = false;
            downloadingScheme = "";
            downloadError = "Download timed out";
        };
        
        xhr.onerror = function() {
            console.log("[SchemeDownloader] Request error");
            downloading = false;
            downloadingScheme = "";
            downloadError = "Network error";
        };

        // Use the path from GitHub API (folder/name.json format)
        var url = "https://raw.githubusercontent.com/" + repoOwner + "/" + repoName + "/" + branch + "/" + scheme.path + "/" + scheme.name + ".json";
        console.log("[SchemeDownloader] URL:", url);
        xhr.open("GET", url);
        xhr.send();
    }

    function saveScheme(schemeName, jsonContent) {
        var destDir = Service.SettingsService.configDir + "colorschemes";
        var destFile = destDir + "/" + schemeName + ".json";

        saveProcess.schemeName = schemeName;
        saveProcess.command = ["bash", "-c", 
            "mkdir -p '" + destDir + "' && echo '" + jsonContent.replace(/'/g, "'\\''") + "' > '" + destFile + "'"
        ];
        saveProcess.running = true;
    }

    function deleteScheme(schemeName) {
        var destFile = Service.SettingsService.configDir + "colorschemes/" + schemeName + ".json";
        deleteProcess.schemeName = schemeName;
        deleteProcess.command = ["rm", "-f", destFile];
        deleteProcess.running = true;
    }

    Process {
        id: saveProcess
        property string schemeName: ""

        onExited: function(exitCode) {
            root.downloading = false;
            root.downloadingScheme = "";
            if (exitCode === 0) {
                Service.ColorSchemeService.loadColorSchemes();
            } else {
                root.downloadError = "Failed to save " + schemeName;
            }
        }
    }

    Process {
        id: deleteProcess
        property string schemeName: ""

        onExited: function(exitCode) {
            if (exitCode === 0) {
                Service.ColorSchemeService.loadColorSchemes();
            }
        }
    }

    // Backdrop
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.6)
        
        MouseArea {
            anchors.fill: parent
            onClicked: root.close()
        }
    }

    // Dialog
    Rectangle {
        id: dialog
        anchors.centerIn: parent
        width: 420
        height: 520
        radius: 24
        color: M3Theme.m3SurfaceContainer

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 16

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Rectangle {
                    width: 40
                    height: 40
                    radius: 12
                    color: M3Theme.m3PrimaryContainer

                    Text {
                        anchors.centerIn: parent
                        text: "cloud_download"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 22
                        color: M3Theme.m3OnPrimaryContainer
                    }
                }

                ColumnLayout {
                    spacing: 2

                    Text {
                        text: "Online Themes"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 18
                        font.weight: Font.Bold
                        color: M3Theme.m3OnSurface
                    }

                    Text {
                        text: availableSchemes.length + " themes available"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                        visible: !root.fetching
                    }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: 36
                    height: 36
                    radius: 18
                    color: refreshMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "refresh"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: refreshMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        enabled: !root.fetching
                        onClicked: root.fetchAvailableSchemes()
                    }
                }

                Rectangle {
                    width: 36
                    height: 36
                    radius: 18
                    color: closeMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: closeMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.close()
                    }
                }
            }

            // Error
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                visible: root.downloadError !== ""
                color: M3Theme.m3ErrorContainer
                radius: 10

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    Text {
                        text: "error"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 18
                        color: M3Theme.m3OnErrorContainer
                    }

                    Text {
                        text: root.downloadError
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnErrorContainer
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }
                }
            }

            // Loading
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.fetching
                color: "transparent"

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 12

                    Text {
                        text: "sync"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 40
                        color: M3Theme.m3Primary
                        Layout.alignment: Qt.AlignHCenter
                        
                        RotationAnimator on rotation {
                            from: 0
                            to: 360
                            duration: 1000
                            loops: Animation.Infinite
                            running: root.fetching
                        }
                    }

                    Text {
                        text: "Fetching themes..."
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        color: M3Theme.m3OnSurfaceVariant
                        Layout.alignment: Qt.AlignHCenter
                    }
                }
            }

            // List
            ListView {
                id: schemeList
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: !root.fetching && availableSchemes.length > 0
                clip: true
                spacing: 6
                model: availableSchemes
                
                // Smooth scrolling
                flickDeceleration: 3000
                maximumFlickVelocity: 2000
                boundsBehavior: Flickable.StopAtBounds
                
                Behavior on contentY {
                    SmoothedAnimation {
                        duration: 300
                        velocity: -1
                    }
                }

                ScrollBar.vertical: ScrollBar {
                    active: true
                    policy: ScrollBar.AsNeeded
                }

                delegate: Rectangle {
                    width: schemeList.width - 8
                    height: 52
                    radius: 12
                    color: itemMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh

                    property string schemeName: modelData.name
                    property bool installed: root.isSchemeInstalled(schemeName)
                    property bool isDownloading: root.downloading && root.downloadingScheme === schemeName

                    Behavior on color {
                        ColorAnimation { duration: 100 }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        spacing: 12

                        Rectangle {
                            width: 32
                            height: 32
                            radius: 16
                            color: modelData.color || "#888888"
                            
                            Behavior on color {
                                ColorAnimation { duration: 200 }
                            }

                            Text {
                                anchors.centerIn: parent
                                text: schemeName.charAt(0).toUpperCase()
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: "#FFFFFF"
                            }
                        }

                        Text {
                            text: schemeName
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            color: M3Theme.m3OnSurface
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }

                        // Installed badge
                        Rectangle {
                            visible: installed && !isDownloading
                            width: 24
                            height: 24
                            radius: 12
                            color: M3Theme.m3TertiaryContainer

                            Text {
                                anchors.centerIn: parent
                                text: "check"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 16
                                color: M3Theme.m3OnTertiaryContainer
                            }
                        }

                        // Action button
                        Rectangle {
                            width: 36
                            height: 36
                            radius: 18
                            visible: !isDownloading
                            color: actionMA.containsMouse ? (installed ? M3Theme.m3ErrorContainer : M3Theme.m3PrimaryContainer) : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: installed ? "delete" : "download"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 20
                                color: installed ? M3Theme.m3Error : M3Theme.m3Primary
                            }

                            MouseArea {
                                id: actionMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                enabled: !root.downloading
                                onClicked: {
                                    if (installed) {
                                        root.deleteScheme(schemeName);
                                    } else {
                                        root.downloadScheme(modelData);
                                    }
                                }
                            }
                        }

                        // Downloading indicator
                        Text {
                            visible: isDownloading
                            text: "sync"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 20
                            color: M3Theme.m3Primary
                            
                            RotationAnimator on rotation {
                                from: 0
                                to: 360
                                duration: 1000
                                loops: Animation.Infinite
                                running: isDownloading
                            }
                        }
                    }

                    MouseArea {
                        id: itemMA
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.NoButton
                    }
                }
            }

            // Empty state
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: !root.fetching && availableSchemes.length === 0 && root.downloadError === ""
                color: "transparent"

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: "cloud_off"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 48
                        color: M3Theme.m3OnSurfaceVariant
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "No themes found"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        color: M3Theme.m3OnSurfaceVariant
                        Layout.alignment: Qt.AlignHCenter
                    }
                }
            }

            // Footer
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                radius: 8
                color: M3Theme.m3SurfaceContainerHighest

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 6

                    Text {
                        text: "github"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 16
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Text {
                        text: repoOwner + "/" + repoName
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        color: M3Theme.m3OnSurfaceVariant
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }
}
