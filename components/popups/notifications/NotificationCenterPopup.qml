import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Services.Notifications
import "../../theme"
import "../../ui" as UI
import "../../../service" as Service

// Material 3 Notification Center Popup
// Refactored to use UI.PopupBase
UI.PopupBase {
    id: notificationPopup

    // Popup configuration
    popupWidth: 360
    popupHeight: 480
    contentMargins: 16

    onIsOpenChanged: {
        if (isOpen) {
            Service.NotificationService.markAllRead();
        }
    }

    // Popup content
    content: ColumnLayout {
        anchors.fill: parent
        spacing: 12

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
                    text: "notifications"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 22
                    color: M3Theme.m3OnPrimaryContainer
                }
            }

            Column {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: "Notifications"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 18
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurface
                }

                Text {
                    text: Service.NotificationService.notificationHistory.length + " notifications"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 12
                    color: M3Theme.m3OnSurfaceVariant
                }
            }

            // DND Toggle
            UI.IconButton {
                icon: Service.SettingsService.doNotDisturb ? "do_not_disturb_on" : "do_not_disturb_off"
                variant: Service.SettingsService.doNotDisturb ? "tonal" : "standard"
                size: "small"
                tooltip: Service.SettingsService.doNotDisturb ? "Turn off Do Not Disturb" : "Turn on Do Not Disturb"
                onClicked: Service.SettingsService.setDoNotDisturb(!Service.SettingsService.doNotDisturb)
            }

            // Clear all
            UI.IconButton {
                visible: Service.NotificationService.notificationHistory.length > 0
                icon: "delete_sweep"
                variant: "standard"
                size: "small"
                tooltip: "Clear all notifications"
                onClicked: {
                    Service.NotificationService.dismissAll();
                    Service.NotificationService.clearHistory();
                }
            }
        }

        // Divider
        UI.Divider {
            Layout.fillWidth: true
            dividerOpacity: 0.5
        }

        // Content
        Flickable {
            id: notifFlickable
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: contentColumn.implicitHeight
            clip: true
            boundsBehavior: Flickable.DragAndOvershootBounds
            flickDeceleration: 3000
            maximumFlickVelocity: 4000
            
            // Smooth scrolling with mouse wheel
            WheelHandler {
                id: wheelHandler
                target: notifFlickable
                orientation: Qt.Vertical
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                
                onWheel: function(event) {
                    var delta = event.angleDelta.y;
                    var newY = notifFlickable.contentY - delta * 0.8;
                    newY = Math.max(0, Math.min(newY, notifFlickable.contentHeight - notifFlickable.height));
                    scrollAnim.to = newY;
                    scrollAnim.restart();
                }
            }
            
            NumberAnimation {
                id: scrollAnim
                target: notifFlickable
                property: "contentY"
                duration: 150
                easing.type: Easing.OutCubic
            }

            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
                contentItem: Rectangle {
                    implicitWidth: 4
                    radius: 2
                    color: M3Theme.m3OnSurfaceVariant
                    opacity: parent.active ? 0.6 : 0.2
                    
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }
            }

            Column {
                id: contentColumn
                width: parent.width
                spacing: 8

                // Empty state
                Item {
                    width: parent.width
                    height: emptyCol.implicitHeight + 60
                    visible: Service.NotificationService.notificationHistory.length === 0

                    Column {
                        id: emptyCol
                        anchors.centerIn: parent
                        spacing: 12

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 56
                            height: 56
                            radius: 28
                            color: M3Theme.m3SurfaceContainerHigh

                            Text {
                                anchors.centerIn: parent
                                text: "notifications_none"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 28
                                color: M3Theme.m3OnSurfaceVariant
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "All caught up!"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 15
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurface
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "No notifications"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            color: M3Theme.m3OnSurfaceVariant
                        }
                    }
                }

                // Notifications
                Repeater {
                    model: Service.NotificationService.notificationHistory

                    Rectangle {
                        id: notifCard
                        width: contentColumn.width
                        height: notifContent.implicitHeight + 16
                        radius: 14
                        color: notifMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh

                        property bool hovered: notifMA.containsMouse

                        Behavior on color {
                            ColorAnimation {
                                duration: M3Theme.animFast
                            }
                        }

                        // Urgency indicator
                        Rectangle {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            anchors.margins: 3
                            width: 3
                            radius: 1.5
                            color: {
                                if (modelData.urgency === NotificationUrgency.Critical)
                                    return M3Theme.m3Error;
                                if (modelData.urgency === NotificationUrgency.Normal)
                                    return M3Theme.m3Primary;
                                return M3Theme.m3Secondary;
                            }
                        }

                        MouseArea {
                            id: notifMA
                            anchors.fill: parent
                            hoverEnabled: true
                        }

                        ColumnLayout {
                            id: notifContent
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.leftMargin: 14
                            anchors.rightMargin: 10
                            anchors.topMargin: 8
                            spacing: 4

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Rectangle {
                                    width: 28
                                    height: 28
                                    radius: 8
                                    color: M3Theme.m3PrimaryContainer

                                    Image {
                                        id: appIconImg
                                        anchors.centerIn: parent
                                        width: 16
                                        height: 16
                                        source: modelData.appIcon ? "image://icon/" + modelData.appIcon : ""
                                        sourceSize: Qt.size(16, 16)
                                        visible: status === Image.Ready
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "notifications"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 16
                                        color: M3Theme.m3OnPrimaryContainer
                                        visible: !appIconImg.visible
                                    }
                                }

                                Column {
                                    Layout.fillWidth: true
                                    spacing: 1

                                    Text {
                                        width: parent.width
                                        text: modelData.summary || "Notification"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 13
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnSurface
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        text: modelData.appName || "System"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 11
                                        color: M3Theme.m3OnSurfaceVariant
                                    }
                                }

                                Text {
                                    text: formatTime(modelData.time)
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 10
                                    color: M3Theme.m3OnSurfaceVariant
                                }

                                Rectangle {
                                    width: 24
                                    height: 24
                                    radius: 12
                                    color: removeMA.containsMouse ? M3Theme.m3ErrorContainer : "transparent"
                                    opacity: notifCard.hovered ? 1 : 0

                                    Behavior on opacity {
                                        NumberAnimation {
                                            duration: M3Theme.animFast
                                        }
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "close"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 14
                                        color: removeMA.containsMouse ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurfaceVariant
                                    }

                                    MouseArea {
                                        id: removeMA
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            var newHistory = Service.NotificationService.notificationHistory.filter(function (n) {
                                                return n.id !== modelData.id;
                                            });
                                            Service.NotificationService.notificationHistory = newHistory;
                                        }
                                    }
                                }
                            }

                            // Body text
                            Text {
                                Layout.fillWidth: true
                                Layout.leftMargin: 38
                                text: modelData.body || ""
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 12
                                color: M3Theme.m3OnSurfaceVariant
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                                visible: modelData.body !== ""
                                lineHeight: 1.2
                            }
                        }

                        function formatTime(date) {
                            if (!date)
                                return "";
                            var d = new Date(date);
                            var now = new Date();
                            var diff = now - d;
                            var mins = Math.floor(diff / 60000);
                            var hrs = Math.floor(mins / 60);
                            var days = Math.floor(hrs / 24);

                            if (mins < 1)
                                return "now";
                            if (mins < 60)
                                return mins + "m";
                            if (hrs < 24)
                                return hrs + "h";
                            if (days < 7)
                                return days + "d";
                            return d.toLocaleDateString([], {
                                month: 'short',
                                day: 'numeric'
                            });
                        }
                    }
                }

                Item {
                    height: 8
                    width: 1
                }
            }
        }

        // DND Banner
        Rectangle {
            Layout.fillWidth: true
            height: 40
            radius: 12
            color: M3Theme.m3ErrorContainer
            visible: Service.SettingsService.doNotDisturb

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                Text {
                    text: "do_not_disturb_on"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 16
                    color: M3Theme.m3OnErrorContainer
                }

                Text {
                    text: "Do Not Disturb is on"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: M3Theme.m3OnErrorContainer
                    Layout.fillWidth: true
                }

                Rectangle {
                    width: turnOffText.implicitWidth + 14
                    height: 26
                    radius: 13
                    color: turnOffMA.containsMouse ? Qt.rgba(1, 1, 1, 0.15) : "transparent"

                    Text {
                        id: turnOffText
                        anchors.centerIn: parent
                        text: "Turn off"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: M3Theme.m3OnErrorContainer
                    }

                    MouseArea {
                        id: turnOffMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Service.SettingsService.setDoNotDisturb(false)
                    }
                }
            }
        }
    }
}
