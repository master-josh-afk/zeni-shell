import QtQuick
import QtQuick.Layouts
import "../../../service" as Service
import "../../theme"

// M3 Pill Workspace Indicator - Clean & Simple
Rectangle {
    id: root

    implicitHeight: 32
    implicitWidth: workspacesRow.implicitWidth + 20
    radius: 16
    color: Service.SettingsService.showWidgetBackground ? M3Theme.m3SurfaceContainerHigh : "transparent"
    border.width: Service.SettingsService.showWidgetBackground ? 1 : 0
    border.color: Service.SettingsService.showWidgetBackground ? M3Theme.m3OutlineVariant : "transparent"

    // Force refresh when workspaces change
    Connections {
        target: Service.CompositorService
        function onWorkspaceChanged() {
            workspaceRepeater.model = 0;
            workspaceRepeater.model = Service.CompositorService.workspaceCount;
        }
    }

    Row {
        id: workspacesRow
        anchors.centerIn: parent
        spacing: 4

        Repeater {
            id: workspaceRepeater
            model: Service.CompositorService.workspaceCount

            Rectangle {
                id: wsDelegate
                
                property bool isActive: Service.CompositorService.isWorkspaceActive(index)
                property bool hasWindows: Service.CompositorService.hasWindows(index)
                property bool isHovered: wsMA.containsMouse

                width: isActive ? 28 : 20
                height: 20
                radius: 10
                anchors.verticalCenter: parent.verticalCenter
                
                color: {
                    if (isActive) return M3Theme.m3Primary
                    if (isHovered) return Qt.rgba(M3Theme.m3Primary.r, M3Theme.m3Primary.g, M3Theme.m3Primary.b, 0.15)
                    if (hasWindows) return Qt.rgba(M3Theme.m3Primary.r, M3Theme.m3Primary.g, M3Theme.m3Primary.b, 0.08)
                    return Qt.rgba(M3Theme.m3OnSurface.r, M3Theme.m3OnSurface.g, M3Theme.m3OnSurface.b, 0.06)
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

                Text {
                    anchors.centerIn: parent
                    text: Service.SettingsService.workspaceLabelStyle === "letters" ? String.fromCharCode(65 + index) : (index + 1)
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 11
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
                    onClicked: {
                        clickAnim.restart()
                        if (!wsDelegate.isActive) {
                            switchTimer.targetIndex = index
                            switchTimer.start()
                        }
                    }
                }

                Timer {
                    id: switchTimer
                    property int targetIndex: 0
                    interval: 100
                    onTriggered: Service.CompositorService.switchToWorkspaceByIndex(targetIndex)
                }

                scale: 1.0
                SequentialAnimation {
                    id: clickAnim
                    NumberAnimation {
                        target: wsDelegate
                        property: "scale"
                        to: 0.88
                        duration: 60
                        easing.type: Easing.OutQuad
                    }
                    NumberAnimation {
                        target: wsDelegate
                        property: "scale"
                        to: 1.06
                        duration: 100
                        easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        target: wsDelegate
                        property: "scale"
                        to: 1.0
                        duration: 80
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }
}
