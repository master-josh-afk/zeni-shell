import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../theme"
import "../../../service" as Service

Item {
    id: centerDisplay

    property bool isOpen: false
    signal clicked

    implicitWidth: contentLoader.implicitWidth
    implicitHeight: 32

    Loader {
        id: contentLoader
        anchors.centerIn: parent
        sourceComponent: Service.CompositorService.hasActiveWindow ? activeWindowComponent : clockComponent
    }

    Component {
        id: activeWindowComponent

        Row {
            spacing: 8

            Image {
                width: 18
                height: 18
                anchors.verticalCenter: parent.verticalCenter
                source: Service.CompositorService.activeWindowAppId ? Quickshell.iconPath(Service.CompositorService.activeWindowAppId, true) : ""
                sourceSize.width: 18
                sourceSize.height: 18
                visible: status === Image.Ready
                cache: true
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: {
                    const appId = Service.CompositorService.activeWindowAppId;
                    const title = Service.CompositorService.activeWindowTitle;
                    if (!appId)
                        return "";
                    const appName = Service.CompositorService.formatAppName(appId);
                    if (title && title !== appName && title.length > 0) {
                        const shortTitle = title.length > 40 ? title.substring(0, 37) + "..." : title;
                        return appName + " — " + shortTitle;
                    }
                    return appName;
                }
                font.family: M3Theme.fontFamily
                font.pixelSize: 12
                color: M3Theme.m3OnSurface
            }
        }
    }

    Component {
        id: clockComponent

        Rectangle {
            id: clockRect
            width: clockText.implicitWidth + 20
            height: 28
            radius: 14
            color: centerDisplay.isOpen ? M3Theme.m3SecondaryContainer : (clockMouseArea.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent")

            Text {
                id: clockText
                anchors.centerIn: parent
                text: Service.TimeService.dateTime
                color: centerDisplay.isOpen ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface
                font.family: M3Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
            }

            MouseArea {
                id: clockMouseArea
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.NoButton
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: centerDisplay.clicked()
    }
}
