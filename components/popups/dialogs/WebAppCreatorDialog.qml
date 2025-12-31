import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import "../../theme"
import "../../../service" as Service

// Web App Creator - Create desktop shortcuts for web URLs
PanelWindow {
    id: webAppCreator

    signal appCreated(string name, string url, string icon)
    signal cancelled()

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

    property string appName: ""
    property string appUrl: ""
    property string appDescription: ""
    property string appIconPath: ""
    property bool isFetchingIcon: false
    property bool iconFetched: false
    property string fetchError: ""

    function open() {
        appName = ""
        appUrl = ""
        appDescription = ""
        appIconPath = ""
        isFetchingIcon = false
        iconFetched = false
        fetchError = ""
        nameInput.text = ""
        urlInput.text = ""
        descInput.text = ""
        visible = true
        Qt.callLater(function() {
            nameInput.forceActiveFocus()
        })
    }

    function close() {
        visible = false
        cancelled()
    }

    function createApp() {
        if (appName.trim() === "" || appUrl.trim() === "") {
            return
        }
        
        // Ensure URL has protocol
        var finalUrl = appUrl.trim()
        if (!finalUrl.startsWith("http://") && !finalUrl.startsWith("https://")) {
            finalUrl = "https://" + finalUrl
        }
        
        Service.WebAppService.createWebApp(appName.trim(), finalUrl, appDescription.trim(), appIconPath)
        appCreated(appName.trim(), finalUrl, appIconPath)
        visible = false
    }

    function fetchFavicon(url) {
        if (!url || url.trim() === "") return
        
        var finalUrl = url.trim()
        if (!finalUrl.startsWith("http://") && !finalUrl.startsWith("https://")) {
            finalUrl = "https://" + finalUrl
        }
        
        // Extract domain
        var domain = finalUrl.replace(/https?:\/\//, "").split("/")[0]
        
        isFetchingIcon = true
        iconFetched = false
        fetchError = ""
        appIconPath = ""
        
        // Use Google's favicon service or DuckDuckGo's
        faviconFetcher.domain = domain
        faviconFetcher.fetchFavicon(domain)
    }

    // Favicon fetcher
    QtObject {
        id: faviconFetcher
        property string domain: ""
        property string iconDir: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/zenith-shell/webapps/"
        
        function fetchFavicon(domain) {
            // Create cache directory and download favicon
            // Try multiple favicon sources
            var iconPath = iconDir + domain.replace(/[^a-zA-Z0-9.-]/g, "_") + ".png"
            
            downloadProcess.iconPath = iconPath
            downloadProcess.domain = domain
            downloadProcess.startDownload()
        }
    }

    Process {
        id: downloadProcess
        property string iconPath: ""
        property string domain: ""
        
        function startDownload() {
            var script = "mkdir -p '" + faviconFetcher.iconDir + "' && "
            script += "curl -sL -o '" + iconPath + "' 'https://www.google.com/s2/favicons?domain=" + domain + "&sz=128' 2>/dev/null"
            script += " && file '" + iconPath + "' | grep -q 'image' && echo 'SUCCESS' || "
            script += "(curl -sL -o '" + iconPath + "' 'https://icons.duckduckgo.com/ip3/" + domain + ".ico' 2>/dev/null && echo 'SUCCESS' || echo 'FAILED')"
            command = ["bash", "-c", script]
            running = true
        }
        
        onExited: function(code) {
            webAppCreator.isFetchingIcon = false
            
            if (code === 0) {
                // Check if file exists and has content
                checkProcess.iconPath = iconPath
                checkProcess.startCheck()
            } else {
                webAppCreator.fetchError = "Failed to fetch icon"
                webAppCreator.iconFetched = false
            }
        }
    }

    Process {
        id: checkProcess
        property string iconPath: ""
        
        function startCheck() {
            command = ["bash", "-c", "[ -s '" + iconPath + "' ] && file '" + iconPath + "' | grep -q 'image' && echo 'OK' || echo 'FAIL'"]
            running = true
        }
        
        stdout: SplitParser {
            onRead: function(line) {
                if (line.trim() === "OK") {
                    webAppCreator.appIconPath = checkProcess.iconPath
                    webAppCreator.iconFetched = true
                    webAppCreator.fetchError = ""
                } else {
                    webAppCreator.fetchError = "Invalid icon format"
                    webAppCreator.iconFetched = false
                }
            }
        }
    }

    // Debounce timer for URL input
    Timer {
        id: fetchDebounce
        interval: 800
        onTriggered: {
            if (webAppCreator.appUrl.trim().length > 3) {
                webAppCreator.fetchFavicon(webAppCreator.appUrl)
            }
        }
    }

    // Background overlay
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.6)

        MouseArea {
            anchors.fill: parent
            onClicked: webAppCreator.close()
        }

        // Dialog
        Rectangle {
            id: dialog
            anchors.centerIn: parent
            width: 480
            height: 520
            color: M3Theme.m3SurfaceContainer
            radius: 28

            MouseArea {
                anchors.fill: parent
                onClicked: {} // Prevent click-through
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 20

                // Header
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        width: 48
                        height: 48
                        radius: 14
                        color: M3Theme.m3PrimaryContainer

                        Text {
                            anchors.centerIn: parent
                            text: "add_to_home_screen"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 24
                            color: M3Theme.m3OnPrimaryContainer
                        }
                    }

                    ColumnLayout {
                        spacing: 2

                        Text {
                            text: "Create Web App"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 20
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurface
                        }

                        Text {
                            text: "Turn any website into a desktop app"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 13
                            color: M3Theme.m3OnSurfaceVariant
                        }
                    }

                    Item { Layout.fillWidth: true }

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
                            onClicked: webAppCreator.close()
                        }
                    }
                }

                // Icon Preview + URL Section
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 16

                    // Icon Preview
                    Rectangle {
                        width: 80
                        height: 80
                        radius: 20
                        color: M3Theme.m3SurfaceContainerHigh
                        border.color: webAppCreator.iconFetched ? M3Theme.m3Primary : M3Theme.m3OutlineVariant
                        border.width: webAppCreator.iconFetched ? 2 : 1

                        // Loading spinner
                        Item {
                            anchors.centerIn: parent
                            visible: webAppCreator.isFetchingIcon

                            Text {
                                anchors.centerIn: parent
                                text: "progress_activity"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 32
                                color: M3Theme.m3Primary

                                RotationAnimation on rotation {
                                    from: 0
                                    to: 360
                                    duration: 1000
                                    loops: Animation.Infinite
                                    running: webAppCreator.isFetchingIcon
                                }
                            }
                        }

                        // Fetched icon
                        Image {
                            anchors.centerIn: parent
                            width: 48
                            height: 48
                            source: webAppCreator.appIconPath ? "file://" + webAppCreator.appIconPath : ""
                            visible: webAppCreator.iconFetched && !webAppCreator.isFetchingIcon
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }

                        // Placeholder icon
                        Text {
                            anchors.centerIn: parent
                            text: "language"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 36
                            color: M3Theme.m3OnSurfaceVariant
                            visible: !webAppCreator.iconFetched && !webAppCreator.isFetchingIcon
                        }

                        // Status label
                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottomMargin: -8
                            width: statusText.width + 12
                            height: 18
                            radius: 9
                            color: webAppCreator.isFetchingIcon ? M3Theme.m3TertiaryContainer : 
                                   (webAppCreator.iconFetched ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainerHighest)
                            visible: webAppCreator.appUrl.trim().length > 3

                            Text {
                                id: statusText
                                anchors.centerIn: parent
                                text: webAppCreator.isFetchingIcon ? "Fetching..." : 
                                      (webAppCreator.iconFetched ? "Ready" : "No icon")
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 10
                                font.weight: Font.Medium
                                color: webAppCreator.isFetchingIcon ? M3Theme.m3OnTertiaryContainer : 
                                       (webAppCreator.iconFetched ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant)
                            }
                        }
                    }

                    // URL Input
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 6

                        Text {
                            text: "Website URL *"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 52
                            radius: 12
                            color: M3Theme.m3SurfaceContainerHigh
                            border.color: urlInput.activeFocus ? M3Theme.m3Primary : "transparent"
                            border.width: 2

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 8

                                Text {
                                    text: "link"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 20
                                    color: M3Theme.m3OnSurfaceVariant
                                }

                                TextInput {
                                    id: urlInput
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    verticalAlignment: Text.AlignVCenter
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 15
                                    color: M3Theme.m3OnSurface
                                    selectByMouse: true
                                    clip: true

                                    onTextChanged: {
                                        webAppCreator.appUrl = text
                                        fetchDebounce.restart()
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: "https://music.youtube.com"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 15
                                        color: M3Theme.m3OnSurfaceVariant
                                        opacity: 0.5
                                        visible: !parent.text && !parent.activeFocus
                                    }
                                }
                            }
                        }

                        Text {
                            text: "Icon will be fetched automatically"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            color: M3Theme.m3OnSurfaceVariant
                            opacity: 0.7
                        }
                    }
                }

                // App Name
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: "App Name *"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 52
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
                            selectByMouse: true
                            clip: true

                            onTextChanged: webAppCreator.appName = text

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "e.g. YouTube Music"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 15
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: 0.5
                                visible: !parent.text && !parent.activeFocus
                            }
                        }
                    }
                }

                // Description (optional)
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: "Description (optional)"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 52
                        radius: 12
                        color: M3Theme.m3SurfaceContainerHigh
                        border.color: descInput.activeFocus ? M3Theme.m3Primary : "transparent"
                        border.width: 2

                        TextInput {
                            id: descInput
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 16
                            verticalAlignment: Text.AlignVCenter
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 15
                            color: M3Theme.m3OnSurface
                            selectByMouse: true
                            clip: true

                            onTextChanged: webAppCreator.appDescription = text

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "A short description..."
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 15
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: 0.5
                                visible: !parent.text && !parent.activeFocus
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                // Buttons
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Item { Layout.fillWidth: true }

                    // Cancel
                    Rectangle {
                        width: cancelRow.width + 32
                        height: 44
                        radius: 22
                        color: cancelBtnMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
                        border.color: M3Theme.m3OutlineVariant
                        border.width: 1

                        Row {
                            id: cancelRow
                            anchors.centerIn: parent
                            spacing: 8

                            Text {
                                text: "Cancel"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 14
                                font.weight: Font.Medium
                                color: M3Theme.m3OnSurface
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        MouseArea {
                            id: cancelBtnMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: webAppCreator.close()
                        }
                    }

                    // Create
                    Rectangle {
                        width: createRow.width + 32
                        height: 44
                        radius: 22
                        color: createBtnMA.containsMouse ? M3Theme.m3PrimaryContainer : M3Theme.m3Primary
                        opacity: (webAppCreator.appName.trim() !== "" && webAppCreator.appUrl.trim() !== "") ? 1.0 : 0.5

                        Behavior on color { ColorAnimation { duration: 150 } }

                        Row {
                            id: createRow
                            anchors.centerIn: parent
                            spacing: 8

                            Text {
                                text: "add"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 18
                                color: M3Theme.m3OnPrimary
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                text: "Create App"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 14
                                font.weight: Font.Medium
                                color: M3Theme.m3OnPrimary
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        MouseArea {
                            id: createBtnMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            enabled: webAppCreator.appName.trim() !== "" && webAppCreator.appUrl.trim() !== ""
                            onClicked: webAppCreator.createApp()
                        }
                    }
                }
            }
        }
    }

    // Keyboard shortcuts
    Shortcut {
        sequence: "Escape"
        onActivated: webAppCreator.close()
    }

    Shortcut {
        sequence: "Return"
        onActivated: webAppCreator.createApp()
    }
}
