import QtQuick
import "../../theme"
import "../../../service" as Service

Rectangle {
    id: volumeWidget

    property bool isOpen: false
    signal clicked

    width: 32
    height: 32
    radius: 16
    color: isOpen ? M3Theme.m3SecondaryContainer : (volumeMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : (Service.SettingsService.showWidgetBackground ? M3Theme.m3SurfaceContainerHigh : "transparent"))
    border.width: Service.SettingsService.showWidgetBackground ? 1 : 0
    border.color: Service.SettingsService.showWidgetBackground ? M3Theme.m3OutlineVariant : "transparent"
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined

    Text {
        anchors.centerIn: parent
        text: {
            if (Service.VolumeService.muted)
                return "volume_off";
            if (Service.VolumeService.volume > 66)
                return "volume_up";
            if (Service.VolumeService.volume > 33)
                return "volume_down";
            if (Service.VolumeService.volume > 0)
                return "volume_mute";
            return "volume_off";
        }
        font.family: "Material Symbols Outlined"
        font.pixelSize: 20
        color: {
            if (volumeWidget.isOpen)
                return M3Theme.m3OnSecondaryContainer;
            if (Service.VolumeService.muted)
                return "#f87171";
            return M3Theme.m3OnSurfaceVariant;
        }
    }

    MouseArea {
        id: volumeMA
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: volumeWidget.clicked()
    }
}
