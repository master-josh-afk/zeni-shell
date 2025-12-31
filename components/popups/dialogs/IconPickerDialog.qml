import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Universal
import QtQuick.Controls.Material
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import "."
import "../../theme"

// Icon picker dialog
PanelWindow {
    id: iconPicker

    signal iconSelected(string iconName)
    signal cancelled()

    visible: false

    // CRITICAL: This makes it a fullscreen overlay with keyboard focus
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

    property var allIcons: [
        "dashboard", "grid_view", "apps", "widgets", "menu", "home", "search", "settings",
        "star", "favorite", "bolt", "rocket_launch", "explore", "extension", "api", "code",
        "terminal", "computer", "laptop", "smart_display", "desktop_windows", "dns", "lan",
        "wifi", "bluetooth", "security", "lock", "key", "visibility", "account_circle", "person",
        "group", "folder", "folder_open", "cloud", "cloud_queue", "download", "upload", "sync",
        "schedule", "calendar_today", "event", "alarm", "timer", "work", "school", "science",
        "palette", "image", "music_note", "movie", "games", "sports_esports", "directions_car",
        "directions_bus", "flight", "local_shipping", "map", "place", "my_location", "navigation",
        "call", "chat", "mail", "send", "notifications", "notifications_active", "info", "help",
        "warning", "error", "check_circle", "cancel", "add_circle", "remove_circle", "play_arrow",
        "pause", "stop", "volume_up", "volume_off", "mic", "mic_off", "camera_alt", "videocam",
        "battery_full", "battery_charging_full", "power", "power_settings_new", "restart_alt",
        "logout"
    ]

    property var filteredIcons: allIcons

    function open() {
        searchBuffer = ""
        searchInput.text = ""
        filterIcons("")
        visible = true
        Qt.callLater(function() {
            searchInput.forceActiveFocus()
        })
    }

    function close() {
        visible = false
    }

    property string searchBuffer: ""

    function filterIcons(query) {
        if (query === "") {
            filteredIcons = allIcons;
            return;
        }

        var result = [];
        var lowerQuery = query.toLowerCase();
        for (var i = 0; i < allIcons.length; i++) {
            if (allIcons[i].indexOf(lowerQuery) !== -1) {
                result.push(allIcons[i]);
            }
        }
        filteredIcons = result;
    }

    // Background overlay
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.6)

        MouseArea {
            anchors.fill: parent
            onClicked: iconPicker.cancelled()
        }

        // Dialog centered on screen
        Rectangle {
            id: dialog
            anchors.centerIn: parent
            width: 500
            height: 600
            color: M3Theme.m3SurfaceContainer
            radius: 24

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

                    Text {
                        text: "sentiment_satisfied"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: M3Theme.m3Primary
                    }

                    Text {
                        text: "Choose Icon"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 20
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                    }

                    Item { Layout.fillWidth: true }

                    M3IconButton {
                        icon: "close"
                        onClicked: iconPicker.cancelled()
                    }
                }

                // Search Input
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 52
                    color: M3Theme.m3SurfaceContainerHigh
                    radius: 26

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 12

                        Text {
                            text: "search"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 24
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        TextInput {
                            id: searchInput
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            verticalAlignment: Text.AlignVCenter
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 16
                            color: M3Theme.m3OnSurface
                            selectByMouse: true
                            clip: true
                            focus: true

                            Text {
                                text: "Search icons..."
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 16
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: 0.5
                                visible: !searchInput.text && !searchInput.activeFocus
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            onTextChanged: iconPicker.filterIcons(text)
                        }
                    }
                }

                // Grid View
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: M3Theme.m3SurfaceContainerHigh
                    radius: 16
                    clip: true

                    GridView {
                        id: iconGrid
                        anchors.fill: parent
                        anchors.margins: 12
                        cellWidth: 64
                        cellHeight: 64
                        model: iconPicker.filteredIcons
                        focus: true

                        delegate: Rectangle {
                            width: 56
                            height: 56
                            radius: 16
                            color: itemMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 4

                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: modelData
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 28
                                    color: M3Theme.m3OnSurface
                                }
                            }

                            MouseArea {
                                id: itemMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    iconPicker.iconSelected(modelData)
                                    iconPicker.close()
                                }
                            }

                            // Tooltip for icon name
                            ToolTip {
                                visible: itemMA.containsMouse
                                text: modelData
                                delay: 500
                                timeout: 3000
                                contentItem: Text {
                                    text: modelData
                                    font.family: M3Theme.fontFamily
                                    color: M3Theme.m3OnSurface
                                }
                                background: Rectangle {
                                    color: M3Theme.m3SurfaceContainerHighest
                                    radius: 4
                                }
                            }
                        }

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                            width: 8
                            background: Rectangle {
                                color: "transparent"
                            }
                            contentItem: Rectangle {
                                radius: 4
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: 0.3
                            }
                        }
                    }
                }

                // Distro Logo Option
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 56
                    color: "transparent"

                    Button {
                        anchors.fill: parent
                        
                        background: Rectangle {
                            color: parent.down ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainerHigh
                            radius: 28
                            border.color: M3Theme.m3OutlineVariant
                            border.width: 1
                        }

                        contentItem: RowLayout {
                            spacing: 12
                            Item { Layout.fillWidth: true }
                            
                            // Emulate distro logo with circle
                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: "transparent"
                                border.width: 2
                                border.color: M3Theme.m3Primary
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: "L"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: M3Theme.m3Primary
                                }
                            }

                            Text {
                                text: "Use Distro/System Logo"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 14
                                font.weight: Font.Medium
                                color: M3Theme.m3Primary
                            }
                            Item { Layout.fillWidth: true }
                        }

                        onClicked: {
                            iconPicker.iconSelected("distro")
                            iconPicker.close()
                        }
                    }
                }
            }
        }
    }
}