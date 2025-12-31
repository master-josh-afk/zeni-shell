import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../../service" as Service

Rectangle {
    id: notificationWidget

    property bool isOpen: false
    property int unreadCount: Service.NotificationService.unreadCount || 0
    property bool isDnd: Service.SettingsService.doNotDisturb
    signal clicked

    width: 32
    height: 32
    radius: 16
    color: isOpen ? M3Theme.m3SecondaryContainer : (notifMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : (Service.SettingsService.showWidgetBackground ? M3Theme.m3SurfaceContainerHigh : "transparent"))
    border.width: Service.SettingsService.showWidgetBackground ? 1 : 0
    border.color: Service.SettingsService.showWidgetBackground ? M3Theme.m3OutlineVariant : "transparent"
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined

    Behavior on color {
        ColorAnimation {
            duration: M3Theme.animNormal
        }
    }

    // Bell icon
    Text {
        id: bellIcon
        anchors.centerIn: parent
        text: {
            if (isDnd) return "notifications_paused";
            if (unreadCount > 0) return "notifications_active";
            return "notifications";
        }
        font.family: "Material Symbols Outlined"
        font.pixelSize: 20
        color: {
            if (isOpen) return M3Theme.m3OnSecondaryContainer;
            if (isDnd) return M3Theme.m3Error;
            if (unreadCount > 0) return M3Theme.m3Primary;
            return M3Theme.m3OnSurfaceVariant;
        }

        transform: Rotation {
            id: bellRotation
            origin.x: 10
            origin.y: 0
            angle: 0
        }

        // Bell shake animation for new notifications
        SequentialAnimation {
            id: bellShake
            running: unreadCount > 0
            loops: 2
            NumberAnimation { target: bellRotation; property: "angle"; to: 15; duration: 60 }
            NumberAnimation { target: bellRotation; property: "angle"; to: -15; duration: 60 }
            NumberAnimation { target: bellRotation; property: "angle"; to: 10; duration: 50 }
            NumberAnimation { target: bellRotation; property: "angle"; to: -10; duration: 50 }
            NumberAnimation { target: bellRotation; property: "angle"; to: 0; duration: 50 }
            PauseAnimation { duration: 500 }
        }
    }

    // Unread badge
    Rectangle {
        id: badge
        visible: unreadCount > 0 && !isDnd
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 2
        anchors.rightMargin: 2
        width: unreadCount > 9 ? 16 : 12
        height: 12
        radius: 6
        color: M3Theme.m3Error

        Text {
            anchors.centerIn: parent
            text: unreadCount > 99 ? "99" : unreadCount.toString()
            font.family: M3Theme.fontFamily
            font.pixelSize: 8
            font.weight: Font.Bold
            color: M3Theme.m3OnError
        }

        // Pulse animation for new notifications
        SequentialAnimation on scale {
            running: unreadCount > 0 && badge.visible
            loops: 2
            NumberAnimation { to: 1.2; duration: M3Theme.animNormal; easing.type: Easing.OutQuad }
            NumberAnimation { to: 1.0; duration: M3Theme.animNormal; easing.type: Easing.InQuad }
        }
    }

    // Small DND indicator dot
    Rectangle {
        visible: isDnd
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 2
        anchors.rightMargin: 2
        width: 8
        height: 8
        radius: 4
        color: M3Theme.m3Error
        border.color: isOpen ? M3Theme.m3SecondaryContainer : M3Theme.m3Surface
        border.width: 1.5
    }

    MouseArea {
        id: notifMA
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: notificationWidget.clicked()
    }
}
