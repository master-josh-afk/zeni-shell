import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../../../service" as Service
import "../../theme"
import "../../ui" as UI

// Background Apps / System Tray Popup
UI.PanelPopupBase {
    id: popup

    popupWidth: 200
    popupHeight: popup.contextMenuVisible ? menuViewHeight : mainViewHeight

    property int mainViewHeight: headerHeight + listHeight + 40
    property int menuViewHeight: menuHeaderHeight + menuListHeight + 40
    property int headerHeight: 30
    property int menuHeaderHeight: 30
    property int listHeight: popup.itemCount > 0 ? Math.min(200, popup.itemCount * 40 + (popup.itemCount - 1) * 2) : 80
    property int menuListHeight: contextMenuOpener && contextMenuOpener.children ? 
        Math.min(200, [...contextMenuOpener.children.values].filter(item => !item.isSeparator).length * 32 + 
        [...contextMenuOpener.children.values].filter(item => item.isSeparator).length * 8) : 80

    property var trayItems: Service.BackgroundAppsService.trayItems
    property int itemCount: Service.BackgroundAppsService.itemCount

    // Context menu state
    property var contextItem: null
    property string contextItemName: ""
    property bool contextMenuVisible: false
    property var contextMenuOpener: null

    Behavior on popupHeight {
        NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
    }

    content: Item {
        id: contentRoot
        clip: true

        // Main view - list of tray items
        Item {
            id: mainView
            width: parent.width
            height: parent.height
            opacity: popup.contextMenuVisible ? 0 : 1
            visible: opacity > 0

            Behavior on opacity {
                NumberAnimation { duration: 150 }
            }

            Column {
                id: contentColumn
                width: parent.width
                spacing: 8

                // Header
                Row {
                    width: parent.width
                    spacing: 8
                    height: 24

                    Text {
                        text: "dock"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 16
                        color: M3Theme.m3Primary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "System Tray"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Item { width: 10; height: 1 }

                    Rectangle {
                        width: 20
                        height: 20
                        radius: 10
                        color: M3Theme.m3SurfaceContainerHighest
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            anchors.centerIn: parent
                            text: popup.itemCount.toString()
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 10
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                        }
                    }
                }

                UI.Divider { width: parent.width }

                // Items list or empty state
                Item {
                    width: parent.width
                    height: popup.listHeight

                    // Empty state
                    Column {
                        visible: popup.itemCount === 0
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: "check_circle"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 28
                            color: M3Theme.m3OnSurfaceVariant
                            opacity: 0.4
                            anchors.horizontalCenter: parent.horizontalCenter
                        }

                        Text {
                            text: "No apps running"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            color: M3Theme.m3OnSurfaceVariant
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }

                    // Tray items list
                    Column {
                        id: itemsColumn
                        visible: popup.itemCount > 0
                        width: parent.width
                        spacing: 2

                        Repeater {
                            model: popup.trayItems

                            Rectangle {
                                id: listItem
                                width: itemsColumn.width
                                height: 40
                                radius: 8
                                color: listItemMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                                property var itemData: modelData
                                property string itemName: itemData ? (itemData.name || itemData.id || "App") : "App"
                                property bool hasValidIcon: itemData && itemData.trayItem && itemData.trayItem.icon

                                Row {
                                    anchors.fill: parent
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8
                                    spacing: 10

                                    // Icon
                                    Rectangle {
                                        width: 28
                                        height: 28
                                        radius: 6
                                        color: M3Theme.m3SurfaceContainerHighest
                                        anchors.verticalCenter: parent.verticalCenter

                                        IconImage {
                                            id: trayIcon
                                            anchors.centerIn: parent
                                            implicitWidth: 18
                                            implicitHeight: 18
                                            source: listItem.hasValidIcon ? listItem.itemData.trayItem.icon : ""
                                            visible: listItem.hasValidIcon && status === Image.Ready
                                        }

                                        Text {
                                            visible: !trayIcon.visible
                                            anchors.centerIn: parent
                                            text: Service.BackgroundAppsService.getAppInitials(listItem.itemName)
                                            font.family: M3Theme.fontFamily
                                            font.pixelSize: 10
                                            font.weight: Font.Bold
                                            color: M3Theme.m3Primary
                                        }
                                    }

                                    // App name
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 46
                                        text: listItem.itemName
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 12
                                        color: M3Theme.m3OnSurface
                                        elide: Text.ElideRight
                                    }
                                }

                                // Menu opener for this item
                                QsMenuOpener {
                                    id: menuOpener
                                    menu: listItem.itemData && listItem.itemData.trayItem ? listItem.itemData.trayItem.menu : null
                                }

                                MouseArea {
                                    id: listItemMA
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton

                                    onClicked: function(mouse) {
                                        if (!listItem.itemData) return;

                                        if (mouse.button === Qt.LeftButton) {
                                            Service.BackgroundAppsService.activateItem(listItem.itemData);
                                            popup.close();
                                        } else if (mouse.button === Qt.RightButton) {
                                            if (menuOpener.menu) {
                                                popup.contextItem = listItem.itemData;
                                                popup.contextItemName = listItem.itemName;
                                                popup.contextMenuOpener = menuOpener;
                                                popup.contextMenuVisible = true;
                                            } else {
                                                Service.BackgroundAppsService.secondaryActivate(listItem.itemData);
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

        // Context menu view - replaces main view when visible
        Item {
            id: menuView
            width: parent.width
            height: parent.height
            opacity: popup.contextMenuVisible ? 1 : 0
            visible: opacity > 0

            Behavior on opacity {
                NumberAnimation { duration: 150 }
            }

            Column {
                width: parent.width
                spacing: 8

                // Header with back button
                Row {
                    width: parent.width
                    spacing: 6
                    height: 24

                    // Back button
                    Rectangle {
                        width: 24
                        height: 24
                        radius: 12
                        color: backMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            anchors.centerIn: parent
                            text: "arrow_back"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 16
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        MouseArea {
                            id: backMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: popup.contextMenuVisible = false
                        }
                    }

                    Text {
                        text: popup.contextItemName
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        width: parent.width - 34
                    }
                }

                UI.Divider { width: parent.width }

                // Menu items
                Column {
                    width: parent.width
                    spacing: 2

                    Repeater {
                        model: popup.contextMenuOpener && popup.contextMenuOpener.children ? [...popup.contextMenuOpener.children.values] : []

                        Rectangle {
                            width: parent.width
                            height: modelData.isSeparator ? 8 : 32
                            radius: 6
                            color: menuItemMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"
                            visible: !modelData.isSeparator || index > 0

                            // Separator
                            Rectangle {
                                visible: modelData.isSeparator
                                width: parent.width - 16
                                height: 1
                                anchors.centerIn: parent
                                color: M3Theme.m3OutlineVariant
                                opacity: 0.5
                            }

                            // Menu item content
                            Text {
                                visible: !modelData.isSeparator
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 8
                                anchors.right: parent.right
                                anchors.rightMargin: 8
                                text: modelData.text ? modelData.text.replace(/[\n\r]+/g, ' ') : ""
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 12
                                color: modelData.enabled !== false ? M3Theme.m3OnSurface : M3Theme.m3OnSurfaceVariant
                                elide: Text.ElideRight
                            }

                            MouseArea {
                                id: menuItemMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: modelData.isSeparator ? Qt.ArrowCursor : Qt.PointingHandCursor
                                enabled: !modelData.isSeparator && modelData.enabled !== false

                                onClicked: {
                                    if (modelData && !modelData.isSeparator && modelData.enabled !== false) {
                                        modelData.triggered();
                                        popup.contextMenuVisible = false;
                                        popup.close();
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
