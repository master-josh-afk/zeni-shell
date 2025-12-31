import QtQuick
import "../../theme"
import "../../../service" as Service

Rectangle {
    id: dashboardWidget

    property bool isOpen: false
    signal clicked

    width: 32
    height: 32
    radius: 16
    color: isOpen ? M3Theme.m3SecondaryContainer : (dashboardMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : (Service.SettingsService.showWidgetBackground ? M3Theme.m3SurfaceContainerHigh : "transparent"))
    border.width: Service.SettingsService.showWidgetBackground ? 1 : 0
    border.color: Service.SettingsService.showWidgetBackground ? M3Theme.m3OutlineVariant : "transparent"
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined

    Row {
        anchors.centerIn: parent
        spacing: 0

        Text {
            text: Service.SettingsService.dashboardIcon
            font.family: "Material Symbols Outlined"
            font.pixelSize: 18
            color: dashboardWidget.isOpen ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant
            visible: Service.SettingsService.dashboardIcon !== "distro"
        }

        Text {
            text: "language"
            font.family: "Material Symbols Outlined"
            font.pixelSize: 18
            color: dashboardWidget.isOpen ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant
            visible: Service.SettingsService.dashboardIcon === "distro"
                     && (!Service.DistroService.distroLogoPath || Service.DistroService.distroLogoPath === "")
        }

        Image {
            source: Service.DistroService.distroLogoPath
            width: 18
            height: 18
            sourceSize.width: 18
            sourceSize.height: 18
            fillMode: Image.PreserveAspectFit
            visible: Service.SettingsService.dashboardIcon === "distro"
                     && Service.DistroService.distroLogoPath !== ""
        }
    }

    MouseArea {
        id: dashboardMA
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: dashboardWidget.clicked()
    }
}
