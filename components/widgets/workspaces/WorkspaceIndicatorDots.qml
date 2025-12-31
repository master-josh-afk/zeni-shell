import QtQuick
import QtQuick.Layouts
import "../../../service" as Service
import "../../theme"

// M3 Clean Dots Workspace Indicator
Item {
    id: root

    implicitWidth: workspacesRow.implicitWidth + 16
    implicitHeight: 28

    Layout.preferredWidth: workspacesRow.implicitWidth + 16
    Layout.preferredHeight: 28
    Layout.alignment: Qt.AlignVCenter

    Row {
        id: workspacesRow
        anchors.centerIn: parent
        spacing: 8

        Repeater {
            model: Math.max(5, Service.CompositorService.workspaceCount)

            Rectangle {
                property bool isActive: Service.CompositorService.isWorkspaceActive(index)
                property bool isHovered: wsMA.containsMouse
                property bool hasWindows: Service.CompositorService.hasWindows(index)

                width: isActive ? 16 : 8
                height: 8
                radius: 4
                anchors.verticalCenter: parent.verticalCenter

                color: {
                    if (isActive) return M3Theme.m3Primary
                    if (isHovered) return Qt.rgba(M3Theme.m3Primary.r, M3Theme.m3Primary.g, M3Theme.m3Primary.b, 0.5)
                    if (hasWindows) return Qt.rgba(M3Theme.m3Primary.r, M3Theme.m3Primary.g, M3Theme.m3Primary.b, 0.3)
                    return Qt.rgba(M3Theme.m3OnSurface.r, M3Theme.m3OnSurface.g, M3Theme.m3OnSurface.b, 0.15)
                }

                Behavior on width {
                    NumberAnimation {
                        duration: M3Theme.animMedium
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on color {
                    ColorAnimation { duration: M3Theme.animNormal }
                }

                MouseArea {
                    id: wsMA
                    anchors.fill: parent
                    anchors.margins: -4
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Service.CompositorService.switchToWorkspaceByIndex(index)
                }

                scale: wsMA.pressed ? 0.9 : 1.0

                Behavior on scale {
                    NumberAnimation {
                        duration: 100
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }
}
