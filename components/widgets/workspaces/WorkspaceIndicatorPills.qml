import QtQuick
import QtQuick.Layouts
import "../../../service" as Service
import "../../theme"

// M3 Clean Pills Workspace Indicator
RowLayout {
    id: root

    spacing: 6
    Layout.alignment: Qt.AlignVCenter

    Repeater {
        model: Math.max(5, Service.CompositorService.workspaceCount)

        Rectangle {
            property bool isActive: Service.CompositorService.isWorkspaceActive(index)
            property bool isHovered: wsMA.containsMouse
            property bool hasWindows: Service.CompositorService.hasWindows(index)

            Layout.preferredWidth: isActive ? 32 : 24
            Layout.preferredHeight: 24
            radius: 12

            color: {
                if (isActive) return M3Theme.m3Primary
                if (isHovered) return Qt.rgba(M3Theme.m3Primary.r, M3Theme.m3Primary.g, M3Theme.m3Primary.b, 0.18)
                if (hasWindows) return Qt.rgba(M3Theme.m3Primary.r, M3Theme.m3Primary.g, M3Theme.m3Primary.b, 0.1)
                return Qt.rgba(M3Theme.m3OnSurface.r, M3Theme.m3OnSurface.g, M3Theme.m3OnSurface.b, 0.08)
            }

            Behavior on Layout.preferredWidth {
                NumberAnimation {
                    duration: M3Theme.animMedium
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on color {
                ColorAnimation { duration: M3Theme.animNormal }
            }

            Text {
                anchors.centerIn: parent
                text: Service.SettingsService.workspaceLabelStyle === "letters" ? String.fromCharCode(65 + index) : (index + 1)
                font.family: M3Theme.fontFamily
                font.pixelSize: 12
                font.weight: isActive ? Font.Bold : Font.Medium
                color: {
                    if (isActive) return M3Theme.m3OnPrimary
                    if (hasWindows) return M3Theme.m3Primary
                    return M3Theme.m3OnSurfaceVariant
                }

                Behavior on color {
                    ColorAnimation { duration: M3Theme.animNormal }
                }
            }

            MouseArea {
                id: wsMA
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Service.CompositorService.switchToWorkspaceByIndex(index)
            }

            scale: wsMA.pressed ? 0.92 : 1.0

            Behavior on scale {
                NumberAnimation {
                    duration: 100
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}
