import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../theme"
import "../../ui" as UI
import "../../../service" as Service

// Apps Settings Tab - Web Apps & Browser
ColumnLayout {
    id: root
    spacing: 16

    // ========================================
    // Web Apps Card
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        radius: 20
        color: M3Theme.m3SurfaceContainer
        implicitHeight: webAppsColumn.implicitHeight + 32

        ColumnLayout {
            id: webAppsColumn
            anchors.fill: parent
            anchors.margins: 16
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
                        text: "add_to_home_screen"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnPrimaryContainer
                    }
                }

                ColumnLayout {
                    spacing: 2

                    Text {
                        text: "Web Apps"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                    }

                    Text {
                        text: "Create desktop apps from websites"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }

                Item { Layout.fillWidth: true }

                // Create Web App Button
                Rectangle {
                    width: createWebAppRow.width + 20
                    height: 36
                    radius: 18
                    color: createWebAppMA.containsMouse ? M3Theme.m3PrimaryContainer : M3Theme.m3Primary

                    Behavior on color { ColorAnimation { duration: 150 } }

                    Row {
                        id: createWebAppRow
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: "add"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: createWebAppMA.containsMouse ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnPrimary
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: "Create"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            color: createWebAppMA.containsMouse ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnPrimary
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        id: createWebAppMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Service.IpcService.closeSettings()
                            Service.IpcService.openWebAppCreator()
                        }
                    }
                }
            }

            // Divider
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: M3Theme.m3OutlineVariant
                opacity: 0.5
            }

            // Browser Selection
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Default Browser for Web Apps"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurfaceVariant
                }

                // Browser options
                Flow {
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: [
                            { id: "chromium", name: "Chromium", icon: "public" },
                            { id: "google-chrome-stable", name: "Chrome", icon: "public" },
                            { id: "brave-browser", name: "Brave", icon: "shield" },
                            { id: "firefox", name: "Firefox", icon: "local_fire_department" },
                            { id: "microsoft-edge-stable", name: "Edge", icon: "public" }
                        ]

                        Rectangle {
                            width: browserItemRow.width + 20
                            height: 36
                            radius: 18
                            color: Service.SettingsService.webAppBrowser === modelData.id ? M3Theme.m3PrimaryContainer : 
                                   (browserItemMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh)
                            border.color: Service.SettingsService.webAppBrowser === modelData.id ? M3Theme.m3Primary : "transparent"
                            border.width: Service.SettingsService.webAppBrowser === modelData.id ? 2 : 0

                            Behavior on color { ColorAnimation { duration: 150 } }

                            Row {
                                id: browserItemRow
                                anchors.centerIn: parent
                                spacing: 6

                                Text {
                                    text: modelData.icon
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 16
                                    color: Service.SettingsService.webAppBrowser === modelData.id ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    text: modelData.name
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 13
                                    color: Service.SettingsService.webAppBrowser === modelData.id ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurface
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            MouseArea {
                                id: browserItemMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Service.SettingsService.setWebAppBrowser(modelData.id)
                            }
                        }
                    }
                }

                Text {
                    text: "Chromium-based browsers support app mode for a native-like experience"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 11
                    color: M3Theme.m3OnSurfaceVariant
                    opacity: 0.7
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }

            // Divider
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: M3Theme.m3OutlineVariant
                opacity: 0.5
                visible: Service.WebAppService.webApps.length > 0
            }

            // Created Web Apps List
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8
                visible: Service.WebAppService.webApps.length > 0

                Text {
                    text: "Your Web Apps"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurfaceVariant
                }

                Repeater {
                    model: Service.WebAppService.webApps

                    Rectangle {
                        Layout.fillWidth: true
                        height: 56
                        radius: 12
                        color: webAppItemMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 12

                            // Icon
                            Rectangle {
                                width: 40
                                height: 40
                                radius: 10
                                color: M3Theme.m3PrimaryContainer

                                Image {
                                    anchors.centerIn: parent
                                    width: 24
                                    height: 24
                                    source: modelData.icon && modelData.icon.startsWith("/") ? "file://" + modelData.icon : ""
                                    visible: modelData.icon && modelData.icon.startsWith("/")
                                    fillMode: Image.PreserveAspectFit
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: "language"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 20
                                    color: M3Theme.m3OnPrimaryContainer
                                    visible: !modelData.icon || !modelData.icon.startsWith("/")
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: modelData.name
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 14
                                    font.weight: Font.Medium
                                    color: M3Theme.m3OnSurface
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: modelData.url
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 11
                                    color: M3Theme.m3OnSurfaceVariant
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }

                            // Launch button
                            Rectangle {
                                width: 32
                                height: 32
                                radius: 16
                                color: launchMA.containsMouse ? M3Theme.m3Primary : "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: "open_in_new"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 18
                                    color: launchMA.containsMouse ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                                }

                                MouseArea {
                                    id: launchMA
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Service.WebAppService.launchWebApp(modelData.id)
                                }
                            }

                            // Delete button
                            Rectangle {
                                width: 32
                                height: 32
                                radius: 16
                                color: deleteMA.containsMouse ? M3Theme.m3ErrorContainer : "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: "delete"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 18
                                    color: deleteMA.containsMouse ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurfaceVariant
                                }

                                MouseArea {
                                    id: deleteMA
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Service.WebAppService.removeWebApp(modelData.id)
                                }
                            }
                        }

                        MouseArea {
                            id: webAppItemMA
                            anchors.fill: parent
                            hoverEnabled: true
                            z: -1
                        }
                    }
                }
            }

            // Empty state
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 140
                visible: Service.WebAppService.webApps.length === 0

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "web"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 48
                        color: M3Theme.m3OnSurfaceVariant
                        opacity: 0.5
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "No web apps yet"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Create your first web app to get started"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                        opacity: 0.7
                    }
                }
            }
        }
    }
}
