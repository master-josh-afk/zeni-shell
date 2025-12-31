import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import "."
import "../../theme"

PanelWindow {
    id: fileBrowser

    property string homePath: Quickshell.env("HOME") || "/home"
    property string currentPath: homePath + "/Pictures"
    property var imageExtensions: [".png", ".jpg", ".jpeg", ".webp", ".bmp", ".gif"]
    property var folderContents: []
    property var imageFiles: []
    property string selectedFile: ""

    signal fileSelected(string path)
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

    function open() {
        currentPath = homePath + "/Pictures"
        selectedFile = ""
        loadDirectory()
        visible = true
    }

    function close() {
        visible = false
    }

    function loadDirectory() {
        folderContents = []
        imageFiles = []
        dirList.command = ["find", currentPath, "-maxdepth", "1", "-type", "f"]
        dirList.running = true
    }

    function isImage(filename) {
        var lower = filename.toLowerCase()
        for (var i = 0; i < imageExtensions.length; i++) {
            if (lower.endsWith(imageExtensions[i]))
                return true
        }
        return false
    }

    function getFileName(path) {
        return path.substring(path.lastIndexOf("/") + 1)
    }

    Process {
        id: dirList
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                var items = data.trim().split("\n")
                var images = []
                for (var i = 0; i < items.length; i++) {
                    var item = items[i].trim()
                    if (item === "" || item === fileBrowser.currentPath)
                        continue
                    var name = fileBrowser.getFileName(item)
                    if (name.startsWith("."))
                        continue
                    if (fileBrowser.isImage(name))
                        images.push(item)
                }
                images.sort((a, b) => fileBrowser.getFileName(a).localeCompare(fileBrowser.getFileName(b)))
                fileBrowser.imageFiles = images
            }
        }
    }

    Process {
        id: subDirList
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                var items = data.trim().split("\n")
                var folders = []
                for (var i = 0; i < items.length; i++) {
                    var item = items[i].trim()
                    if (item === "" || item === fileBrowser.currentPath)
                        continue
                    var name = fileBrowser.getFileName(item)
                    if (name.startsWith("."))
                        continue
                    folders.push({ path: item, name: name })
                }
                folders.sort((a, b) => a.name.localeCompare(b.name))
                fileBrowser.folderContents = folders
            }
        }
    }

    onCurrentPathChanged: {
        subDirList.command = ["find", currentPath, "-maxdepth", "1", "-type", "d"]
        subDirList.running = true
    }

    Shortcut {
        sequence: "Escape"
        onActivated: {
            fileBrowser.cancelled()
            fileBrowser.close()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.75)

        MouseArea {
            anchors.fill: parent
            onClicked: {
                fileBrowser.cancelled()
                fileBrowser.close()
            }
        }

        Rectangle {
            id: dialog
            anchors.centerIn: parent
            width: Math.min(parent.width - 60, 640)
            height: Math.min(parent.height - 60, 500)
            color: M3Theme.m3SurfaceContainer
            radius: 28

            scale: fileBrowser.visible ? 1 : 0.9
            opacity: fileBrowser.visible ? 1 : 0

            Behavior on scale {
                NumberAnimation { duration: M3Theme.animSlow; easing.type: Easing.OutBack }
            }
            Behavior on opacity {
                NumberAnimation { duration: M3Theme.animMedium }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    subfolderPopup.visible = false
                }
            }

            // Subfolder popup - positioned at dialog level for proper z-order
            Rectangle {
                id: subfolderPopup
                visible: false
                x: dialog.width - 200
                y: 130
                width: 200
                height: Math.min(subfolderCol.implicitHeight + 16, 240)
                color: M3Theme.m3SurfaceContainerHighest
                radius: 16
                z: 1000

                // Shadow
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -1
                    radius: 17
                    color: "transparent"
                    border.width: 1
                    border.color: M3Theme.m3Outline
                    opacity: 0.3
                    z: -1
                }

                Flickable {
                    anchors.fill: parent
                    anchors.margins: 8
                    contentHeight: subfolderCol.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: subfolderCol
                        width: parent.width
                        spacing: 2

                        Repeater {
                            model: fileBrowser.folderContents

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44
                                radius: 12
                                color: sfItemMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    spacing: 10

                                    Text {
                                        text: "folder"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 20
                                        color: M3Theme.m3OnSurfaceVariant
                                    }

                                    Text {
                                        text: modelData.name
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 14
                                        color: M3Theme.m3OnSurface
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }

                                MouseArea {
                                    id: sfItemMA
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        fileBrowser.currentPath = modelData.path
                                        fileBrowser.loadDirectory()
                                        subfolderPopup.visible = false
                                    }
                                }
                            }
                        }
                    }
                }
            }

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                // Header
                RowLayout {
                    Layout.fillWidth: true
                    Layout.margins: 20
                    Layout.bottomMargin: 12
                    spacing: 14

                    Rectangle {
                        width: 48
                        height: 48
                        radius: 24
                        color: M3Theme.m3PrimaryContainer

                        Text {
                            anchors.centerIn: parent
                            text: "add_photo_alternate"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 26
                            color: M3Theme.m3OnPrimaryContainer
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: "Choose Picture"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 22
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurface
                        }

                        Text {
                            text: fileBrowser.imageFiles.length + " images"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 13
                            color: M3Theme.m3OnSurfaceVariant
                        }
                    }

                    Rectangle {
                        width: 40
                        height: 40
                        radius: 20
                        color: closeMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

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
                            onClicked: {
                                fileBrowser.cancelled()
                                fileBrowser.close()
                            }
                        }
                    }
                }

                // Folder chips
                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 20
                    Layout.rightMargin: 20
                    Layout.bottomMargin: 12
                    spacing: 8

                    Repeater {
                        model: [
                            { name: "Pictures", path: fileBrowser.homePath + "/Pictures", icon: "image" },
                            { name: "Downloads", path: fileBrowser.homePath + "/Downloads", icon: "download" },
                            { name: "Home", path: fileBrowser.homePath, icon: "home" }
                        ]

                        Rectangle {
                            height: 36
                            width: chipContent.implicitWidth + 24
                            radius: 18
                            color: fileBrowser.currentPath === modelData.path ? M3Theme.m3PrimaryContainer : (chipMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : M3Theme.m3SurfaceContainerHigh)
                            border.width: fileBrowser.currentPath === modelData.path ? 0 : 1
                            border.color: M3Theme.m3Outline
                            opacity: fileBrowser.currentPath === modelData.path ? 1 : 0.8

                            Row {
                                id: chipContent
                                anchors.centerIn: parent
                                spacing: 6

                                Text {
                                    text: modelData.icon
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 18
                                    color: fileBrowser.currentPath === modelData.path ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    text: modelData.name
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 13
                                    font.weight: Font.Medium
                                    color: fileBrowser.currentPath === modelData.path ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurface
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            MouseArea {
                                id: chipMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    fileBrowser.currentPath = modelData.path
                                    fileBrowser.loadDirectory()
                                }
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    // Subfolder selector
                    Rectangle {
                        height: 36
                        width: subfolderContent.implicitWidth + 24
                        radius: 18
                        color: subfolderMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"
                        visible: fileBrowser.folderContents.length > 0

                        Row {
                            id: subfolderContent
                            anchors.centerIn: parent
                            spacing: 4

                            Text {
                                text: "folder"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 18
                                color: M3Theme.m3OnSurfaceVariant
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                text: fileBrowser.folderContents.length.toString()
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 13
                                color: M3Theme.m3OnSurface
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                text: "expand_more"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 20
                                color: M3Theme.m3OnSurfaceVariant
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        MouseArea {
                            id: subfolderMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: subfolderPopup.visible = !subfolderPopup.visible
                        }
                    }
                }


                // Image Grid
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.leftMargin: 20
                    Layout.rightMargin: 20
                    color: M3Theme.m3SurfaceContainerHigh
                    radius: 20
                    clip: true

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 12
                        visible: fileBrowser.imageFiles.length === 0

                        Text {
                            text: "image_not_supported"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 56
                            color: M3Theme.m3OnSurfaceVariant
                            opacity: 0.4
                            Layout.alignment: Qt.AlignHCenter
                        }

                        Text {
                            text: "No images found"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 16
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }

                    GridView {
                        id: imageGrid
                        anchors.fill: parent
                        anchors.margins: 10
                        cellWidth: 105
                        cellHeight: 105
                        clip: true
                        model: fileBrowser.imageFiles
                        visible: fileBrowser.imageFiles.length > 0
                        boundsBehavior: Flickable.DragAndOvershootBounds
                        flickDeceleration: 3000
                        maximumFlickVelocity: 4000

                        WheelHandler {
                            onWheel: function (event) {
                                imageGrid.flick(0, event.angleDelta.y * 12)
                            }
                        }

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                            contentItem: Rectangle {
                                implicitWidth: 5
                                radius: 2.5
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: parent.active ? 0.5 : 0.2
                            }
                        }

                        delegate: Item {
                            width: imageGrid.cellWidth
                            height: imageGrid.cellHeight

                            Rectangle {
                                id: imgCard
                                anchors.fill: parent
                                anchors.margins: 5
                                radius: 14
                                color: M3Theme.m3SurfaceContainerHighest
                                clip: true

                                property bool isSelected: fileBrowser.selectedFile === modelData
                                property bool isHovered: imgMA.containsMouse

                                border.width: isSelected ? 3 : 0
                                border.color: M3Theme.m3Primary

                                Image {
                                    anchors.fill: parent
                                    anchors.margins: imgCard.isSelected ? 3 : 0
                                    source: "file://" + modelData
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    sourceSize.width: 200
                                    sourceSize.height: 200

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
                                            opacity: 0.3
                                        }
                                    }
                                }

                                Rectangle {
                                    anchors.fill: parent
                                    color: "black"
                                    opacity: imgCard.isHovered && !imgCard.isSelected ? 0.12 : 0
                                }

                                Rectangle {
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.margins: 5
                                    width: 24
                                    height: 24
                                    radius: 12
                                    color: M3Theme.m3Primary
                                    visible: imgCard.isSelected

                                    Text {
                                        anchors.centerIn: parent
                                        text: "check"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 16
                                        color: M3Theme.m3OnPrimary
                                    }
                                }

                                MouseArea {
                                    id: imgMA
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: fileBrowser.selectedFile = modelData
                                    onDoubleClicked: {
                                        fileBrowser.selectedFile = modelData
                                        fileBrowser.fileSelected(modelData)
                                        fileBrowser.close()
                                    }
                                }
                            }
                        }
                    }
                }

                // Footer
                RowLayout {
                    Layout.fillWidth: true
                    Layout.margins: 20
                    Layout.topMargin: 12
                    spacing: 12

                    Rectangle {
                        width: 44
                        height: 44
                        radius: 22
                        color: M3Theme.m3SurfaceContainerHigh
                        clip: true
                        visible: fileBrowser.selectedFile !== ""

                        Image {
                            anchors.fill: parent
                            source: fileBrowser.selectedFile ? "file://" + fileBrowser.selectedFile : ""
                            fillMode: Image.PreserveAspectCrop
                        }
                    }

                    Text {
                        text: fileBrowser.selectedFile ? fileBrowser.getFileName(fileBrowser.selectedFile) : "Select an image"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: fileBrowser.selectedFile ? Font.Medium : Font.Normal
                        color: fileBrowser.selectedFile ? M3Theme.m3OnSurface : M3Theme.m3OnSurfaceVariant
                        elide: Text.ElideMiddle
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        width: 88
                        height: 40
                        radius: 20
                        color: cancelBtnMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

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
                                fileBrowser.cancelled()
                                fileBrowser.close()
                            }
                        }
                    }

                    Rectangle {
                        width: 88
                        height: 40
                        radius: 20
                        color: fileBrowser.selectedFile !== "" ? (selectBtnMA.containsMouse ? Qt.lighter(M3Theme.m3Primary, 1.1) : M3Theme.m3Primary) : M3Theme.m3SurfaceContainerHigh

                        Text {
                            anchors.centerIn: parent
                            text: "Select"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: fileBrowser.selectedFile !== "" ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                        }

                        MouseArea {
                            id: selectBtnMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: fileBrowser.selectedFile !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: {
                                if (fileBrowser.selectedFile !== "") {
                                    fileBrowser.fileSelected(fileBrowser.selectedFile)
                                    fileBrowser.close()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
