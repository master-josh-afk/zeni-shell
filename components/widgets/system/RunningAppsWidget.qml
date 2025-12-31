import QtQuick
import "../../../service" as Service
import "../../theme"

// Running Apps Widget - Shows System Tray item count, opens popup on click
Rectangle {
    id: widget

    property bool hovered: mouseArea.containsMouse
    property bool isOpen: false

    // Data from BackgroundAppsService (uses SystemTray)
    property int itemCount: Service.BackgroundAppsService.itemCount

    signal clicked

    width: Math.max(36, contentRow.implicitWidth + 16)
    height: 32
    radius: 16

    color: hovered || isOpen ? M3Theme.m3SurfaceContainerHighest : (Service.SettingsService.showWidgetBackground ? M3Theme.m3SurfaceContainerHigh : "transparent")
    border.width: Service.SettingsService.showWidgetBackground ? 1 : 0
    border.color: Service.SettingsService.showWidgetBackground ? M3Theme.m3OutlineVariant : "transparent"

    Behavior on color {
        ColorAnimation { duration: M3Theme.animNormal }
    }

    Behavior on width {
        NumberAnimation { duration: M3Theme.animNormal; easing.type: Easing.OutCubic }
    }

    // Content row - just icon and count badge
    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: 4

        Text {
            text: "dock"
            font.family: "Material Symbols Outlined"
            font.pixelSize: 18
            color: widget.itemCount > 0 ? M3Theme.m3Primary : M3Theme.m3OnSurfaceVariant
            anchors.verticalCenter: parent.verticalCenter
        }

        // App count badge
        Rectangle {
            visible: widget.itemCount > 0
            width: countText.implicitWidth + 8
            height: 18
            radius: 9
            color: M3Theme.m3PrimaryContainer
            anchors.verticalCenter: parent.verticalCenter

            Text {
                id: countText
                anchors.centerIn: parent
                text: widget.itemCount
                font.family: M3Theme.fontFamily
                font.pixelSize: 11
                font.weight: Font.Medium
                color: M3Theme.m3OnPrimaryContainer
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            widget.clicked();
        }
    }
}
