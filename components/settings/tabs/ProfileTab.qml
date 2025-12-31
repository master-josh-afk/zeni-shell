import QtQuick
import QtQuick.Layouts
import Quickshell
import Qt5Compat.GraphicalEffects
import "../../theme"
import "../../popups"
import "../../../service" as Service

// Profile Settings Tab
ColumnLayout {
    id: root
    spacing: 16

    // Screen reference for dialogs
    required property var screen

    // Avatar Picker expanded state
    property bool avatarPickerExpanded: false

    // Profile Card - Compact horizontal layout
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 120
        radius: 24
        color: M3Theme.m3SurfaceContainerHigh

        RowLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 20

            // Avatar
            Rectangle {
                width: 80
                height: 80
                radius: 40
                color: M3Theme.m3PrimaryContainer

                // Image Avatar with circular mask
                Item {
                    id: avatarImageContainer
                    anchors.fill: parent
                    anchors.margins: 3
                    visible: Service.SettingsService.userIconType === "image"

                    Image {
                        id: avatarImage
                        anchors.fill: parent
                        source: Service.SettingsService.userIconType === "image" ? "file://" + Service.SettingsService.userIcon : ""
                        fillMode: Image.PreserveAspectCrop
                        visible: false
                    }

                    Rectangle {
                        id: avatarMask
                        anchors.fill: parent
                        radius: width / 2
                        visible: false
                    }

                    OpacityMask {
                        anchors.fill: parent
                        source: avatarImage
                        maskSource: avatarMask
                    }
                }

                // Icon fallback
                Text {
                    anchors.centerIn: parent
                    text: Service.SettingsService.userIcon || "person"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 36
                    color: M3Theme.m3OnPrimaryContainer
                    visible: Service.SettingsService.userIconType !== "image"
                }

                // Edit badge
                Rectangle {
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    width: 28
                    height: 28
                    radius: 14
                    color: M3Theme.m3Primary

                    Text {
                        anchors.centerIn: parent
                        text: "edit"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 16
                        color: M3Theme.m3OnPrimary
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.avatarPickerExpanded = !root.avatarPickerExpanded
                    }
                }
            }

            // User info
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 4

                Item { Layout.fillHeight: true }

                Text {
                    text: Service.SettingsService.userName || Quickshell.env("USER") || "User"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 22
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurface
                }

                Text {
                    text: Quickshell.env("USER") + "@" + (Quickshell.env("HOSTNAME") || "localhost")
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 13
                    color: M3Theme.m3OnSurfaceVariant
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // Avatar Picker (expandable)
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: root.avatarPickerExpanded ? avatarPickerContent.implicitHeight + 32 : 0
        radius: 20
        color: M3Theme.m3SurfaceContainerHigh
        clip: true
        visible: root.avatarPickerExpanded
        opacity: root.avatarPickerExpanded ? 1 : 0

        Behavior on Layout.preferredHeight {
            NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation { duration: M3Theme.animNormal }
        }

        ColumnLayout {
            id: avatarPickerContent
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            Text {
                text: "Choose Avatar"
                font.family: M3Theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.Medium
                color: M3Theme.m3OnSurfaceVariant
            }

            // Icon grid
            GridLayout {
                Layout.fillWidth: true
                columns: 8
                rowSpacing: 8
                columnSpacing: 8

                Repeater {
                    model: ["person", "face", "mood", "sentiment_satisfied", "psychology", "self_improvement", "sports_esports", "headphones", "code", "terminal", "computer", "rocket_launch", "pets", "eco", "star", "favorite"]

                    Rectangle {
                        width: 44
                        height: 44
                        radius: 12
                        color: Service.SettingsService.userIcon === modelData && Service.SettingsService.userIconType === "icon" ? M3Theme.m3PrimaryContainer : (iconMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent")

                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 24
                            color: Service.SettingsService.userIcon === modelData && Service.SettingsService.userIconType === "icon" ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                        }

                        MouseArea {
                            id: iconMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Service.SettingsService.setUserIcon(modelData)
                                Service.SettingsService.setUserIconType("icon")
                            }
                        }
                    }
                }
            }

            // Custom image option
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                radius: 12
                color: M3Theme.m3SurfaceContainer

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 8
                    spacing: 10

                    Text {
                        text: "image"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Text {
                        Layout.fillWidth: true
                        text: "Use custom image..."
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Rectangle {
                        width: 32
                        height: 32
                        radius: 16
                        color: customImgMA.containsMouse ? M3Theme.m3PrimaryContainer : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "folder_open"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: customImgMA.containsMouse ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                        }

                        MouseArea {
                            id: customImgMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: profileFileBrowser.open()
                        }
                    }
                }
            }
        }

        FileBrowserDialog {
            id: profileFileBrowser
            screen: root.screen
            onFileSelected: path => {
                Service.SettingsService.setUserIcon(path)
                Service.SettingsService.setUserIconType("image")
            }
        }
    }

    // Display Name
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: nameColumn.implicitHeight + 32
        radius: 20
        color: M3Theme.m3SurfaceContainerHigh

        ColumnLayout {
            id: nameColumn
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            Text {
                text: "Display Name"
                font.family: M3Theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.Medium
                color: M3Theme.m3OnSurfaceVariant
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                radius: 12
                color: M3Theme.m3SurfaceContainer
                border.color: profileNameInput.activeFocus ? M3Theme.m3Primary : M3Theme.m3OutlineVariant
                border.width: profileNameInput.activeFocus ? 2 : 1

                TextInput {
                    id: profileNameInput
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    verticalAlignment: Text.AlignVCenter
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                    text: Service.SettingsService.userName || ""
                    selectByMouse: true
                    onTextChanged: Service.SettingsService.setUserName(text)

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: "Enter your display name"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        color: M3Theme.m3OnSurfaceVariant
                        opacity: 0.5
                        visible: !profileNameInput.text && !profileNameInput.activeFocus
                    }
                }
            }
        }
    }

    Item { Layout.fillHeight: true }
}
