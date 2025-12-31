import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland

import "."
import "../../theme"
import "../../../service" as Service

// Material 3 Clipboard Manager
PanelWindow {
    id: clipboardPopup

    property bool isOpen: false
    visible: isOpen

    // Full screen overlay
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"

    // Keyboard handling
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property string searchQuery: ""
    property var filteredHistory: []
    property int selectedIndex: 0

    // Filter logic - now works with objects {id, preview, isImage}
    function filterHistory() {
        var history = Service.ClipboardService.history;
        if (!history || !Array.isArray(history)) {
            filteredHistory = [];
            selectedIndex = 0;
            return;
        }
        
        if (searchQuery === "") {
            filteredHistory = history;
        } else {
            var query = searchQuery.toLowerCase();
            var result = [];
            for (var i = 0; i < history.length; i++) {
                var item = history[i];
                if (item && item.preview && item.preview.toLowerCase().indexOf(query) !== -1) {
                    result.push(item);
                }
            }
            filteredHistory = result;
        }
        selectedIndex = 0;
    }

    // Connections to Service
    Connections {
        target: Service.ClipboardService
        function onHistoryUpdated() {
            filterHistory();
        }
    }

    function open() {
        searchQuery = "";
        selectedIndex = 0;
        Service.ClipboardService.list();
        filterHistory();
        isOpen = true;
        focusTimer.start();
    }

    function close() {
        isOpen = false;
        searchQuery = "";
    }

    Timer {
        id: focusTimer
        interval: 50
        onTriggered: searchField.forceActiveFocus()
    }

    function selectItem(index) {
        if (index >= 0 && index < filteredHistory.length) {
            var item = filteredHistory[index];
            Service.ClipboardService.copyToClipboard(item.id);
            close();
        }
    }

    // Background scrim
    Rectangle {
        id: scrim
        anchors.fill: parent
        color: "#000000"
        opacity: clipboardPopup.isOpen ? 0.7 : 0

        Behavior on opacity {
            NumberAnimation { duration: M3Theme.animNormal; easing.type: Easing.OutQuad }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: clipboardPopup.close()
        }
    }

    // Main Container
    Rectangle {
        id: contentContainer
        anchors.centerIn: parent
        width: 500
        height: Math.min(parent.height - 80, 600)
        radius: 28
        color: M3Theme.m3SurfaceContainer
        border.color: M3Theme.m3OutlineVariant
        border.width: 1
        clip: true

        opacity: clipboardPopup.isOpen ? 1 : 0
        scale: clipboardPopup.isOpen ? 1 : 0.95

        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
        Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 16

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "content_paste"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 24
                    color: M3Theme.m3Primary
                }

                Text {
                    text: "Clipboard History (" + (Service.ClipboardService.history ? Service.ClipboardService.history.length : 0) + ")"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 20
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurface
                }

                Item { Layout.fillWidth: true }

                // Clear All Button
                Rectangle {
                    height: 32
                    width: 32
                    radius: 16
                    color: clearAllMA.containsMouse ? M3Theme.m3ErrorContainer : "transparent"
                    
                    Text {
                        anchors.centerIn: parent
                        text: "delete_sweep"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: clearAllMA.containsMouse ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: clearAllMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Service.ClipboardService.clearHistory();
                        }
                    }
                }
            }

            // Search Bar
            Rectangle {
                Layout.fillWidth: true
                height: 48
                radius: 24
                color: M3Theme.m3SurfaceContainerHigh

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    Text {
                        text: "search"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    TextInput {
                        id: searchField
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 15
                        color: M3Theme.m3OnSurface
                        selectionColor: M3Theme.m3Primary
                        selectedTextColor: M3Theme.m3OnPrimary
                        clip: true
                        focus: true

                        onTextChanged: {
                            clipboardPopup.searchQuery = text;
                            clipboardPopup.filterHistory();
                        }

                        Keys.onPressed: function(event) {
                            if (event.key === Qt.Key_Escape) {
                                clipboardPopup.close();
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Down) {
                                if (clipboardPopup.filteredHistory.length > 0) {
                                    clipboardPopup.selectedIndex = Math.min(clipboardPopup.selectedIndex + 1, clipboardPopup.filteredHistory.length - 1);
                                    historyList.positionViewAtIndex(clipboardPopup.selectedIndex, ListView.Contain);
                                }
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Up) {
                                if (clipboardPopup.filteredHistory.length > 0) {
                                    clipboardPopup.selectedIndex = Math.max(clipboardPopup.selectedIndex - 1, 0);
                                    historyList.positionViewAtIndex(clipboardPopup.selectedIndex, ListView.Contain);
                                }
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                clipboardPopup.selectItem(clipboardPopup.selectedIndex);
                                event.accepted = true;
                            }
                        }
                    }
                }
            }

            // List with ScrollBar
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ListView {
                    id: historyList
                    anchors.fill: parent
                    clip: true
                    spacing: 4
                    model: clipboardPopup.filteredHistory
                    boundsBehavior: Flickable.StopAtBounds

                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded
                        width: 8
                        
                        contentItem: Rectangle {
                            implicitWidth: 8
                            radius: 4
                            color: M3Theme.m3OnSurfaceVariant
                            opacity: 0.4
                        }
                    }

                    delegate: Rectangle {
                        id: delegateBg
                        width: historyList.width - 12
                        height: 64
                        radius: 12
                        color: index === clipboardPopup.selectedIndex ? M3Theme.m3SecondaryContainer : (itemMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent")

                        // Selection highlight border
                        border.width: index === clipboardPopup.selectedIndex ? 1 : 0
                        border.color: M3Theme.m3Primary

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 16

                            // Icon for type
                            Rectangle {
                                width: 80
                                height: 50
                                radius: 8
                                color: M3Theme.m3SurfaceContainerHighest
                                visible: modelData.isImage
                                clip: true

                                Text {
                                    anchors.centerIn: parent
                                    text: "image"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 20
                                    color: M3Theme.m3OnSurfaceVariant
                                    visible: imgDisplay.status !== Image.Ready
                                }

                                Image {
                                    id: imgDisplay
                                    anchors.fill: parent
                                    source: modelData.isImage && modelData.imagePath ? modelData.imagePath : ""
                                    fillMode: Image.PreserveAspectCrop
                                    visible: status === Image.Ready
                                    asynchronous: true
                                    
                                    // Load image when source becomes empty but should have an image
                                    onStatusChanged: {
                                        if (status === Image.Null && modelData.isImage && !modelData.imagePath) {
                                            Service.ClipboardService.requestImage(modelData.id);
                                        }
                                    }
                                }

                                Component.onCompleted: {
                                    if (modelData.isImage && !modelData.imagePath) {
                                        Service.ClipboardService.requestImage(modelData.id);
                                    }
                                }
                            }

                            // Text content
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.preview ? modelData.preview.replace(/\n/g, " ") : ""
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 14
                                    color: index === clipboardPopup.selectedIndex ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface
                                    elide: Text.ElideRight
                                    maximumLineCount: 1
                                }

                                Text {
                                    text: modelData.isImage ? "Image" : "Text • " + (modelData.preview ? modelData.preview.length : 0) + " chars"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 11
                                    color: index === clipboardPopup.selectedIndex ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant
                                    opacity: 0.7
                                }
                            }

                            // Actions (Copy/Delete) visible on hover/select
                            RowLayout {
                                visible: itemMA.containsMouse || index === clipboardPopup.selectedIndex
                                spacing: 8

                                // Delete button
                                Rectangle {
                                    width: 28
                                    height: 28
                                    radius: 14
                                    color: deleteMA.containsMouse ? M3Theme.m3ErrorContainer : "transparent"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "close"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 16
                                        color: deleteMA.containsMouse ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurfaceVariant
                                    }

                                    MouseArea {
                                        id: deleteMA
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            var item = clipboardPopup.filteredHistory[index];
                                            if (item && item.id) {
                                                Service.ClipboardService.deleteItem(item.id);
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        MouseArea {
                            id: itemMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: clipboardPopup.selectItem(index)
                            onEntered: clipboardPopup.selectedIndex = index
                        }
                    }
                }
            }

            // Footer / Empty State
            Text {
                visible: !clipboardPopup.filteredHistory || clipboardPopup.filteredHistory.length === 0
                text: {
                    if (!Service.ClipboardService.cliphistAvailable) {
                        return "cliphist not installed. Run: sudo pacman -S cliphist";
                    }
                    return searchQuery === "" ? "Clipboard history is empty" : "No matches found";
                }
                Layout.alignment: Qt.AlignHCenter
                font.family: M3Theme.fontFamily
                font.pixelSize: 14
                color: M3Theme.m3OnSurfaceVariant
                opacity: 0.6
                Layout.topMargin: 20
            }
        }
    }
}