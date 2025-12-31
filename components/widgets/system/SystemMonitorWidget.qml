import QtQuick
import QtQuick.Layouts
import "../../../service" as Service
import "../../theme"
import "../../popups"

// System Monitor Widget - Simple text display
Rectangle {
    id: widget

    property bool hovered: mouseArea.containsMouse
    property bool isOpen: false
    property bool includePopup: true

    // Data from service
    property int cpuUsage: Service.SystemMonitorService.cpuUsage
    property int ramUsage: Service.SystemMonitorService.ramUsage
    property int ramUsedGB: Service.SystemMonitorService.ramUsedGB
    property int ramTotalGB: Service.SystemMonitorService.ramTotalGB
    property bool hasTemp: Service.SystemMonitorService.hasTemperature
    property int temperature: Service.SystemMonitorService.temperature

    // Color settings from service
    property bool useColors: Service.SettingsService.sysMonitorUseColors
    property color normalColor: Service.SettingsService.sysMonitorNormalColor
    property color warningColor: Service.SettingsService.sysMonitorWarningColor
    property color criticalColor: Service.SettingsService.sysMonitorCriticalColor

    signal clicked

    // Fixed compact width
    width: contentRow.width + 16
    height: 32
    radius: 16

    color: hovered ? M3Theme.m3SurfaceContainerHighest : (Service.SettingsService.showWidgetBackground ? M3Theme.m3SurfaceContainerHigh : "transparent")
    border.width: Service.SettingsService.showWidgetBackground ? 1 : 0
    border.color: Service.SettingsService.showWidgetBackground ? M3Theme.m3OutlineVariant : "transparent"

    Behavior on color {
        ColorAnimation { duration: M3Theme.animNormal }
    }

    Behavior on width {
        NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic }
    }

    scale: hovered ? 1.02 : 1.0
    Behavior on scale {
        NumberAnimation { duration: M3Theme.animNormal; easing.type: Easing.OutCubic }
    }

    // Get color based on usage level
    function getColor(usage) {
        if (!useColors) return M3Theme.m3OnSurface;
        if (usage >= 80) return criticalColor;
        if (usage >= 60) return warningColor;
        return normalColor;
    }

    // Main content
    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: 4

        // CPU
        Text {
            text: "developer_board"
            font.family: "Material Symbols Outlined"
            font.pixelSize: 14
            color: widget.getColor(widget.cpuUsage)
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: widget.cpuUsage + "%"
            font.family: M3Theme.fontFamily
            font.pixelSize: 12
            font.weight: Font.Medium
            color: widget.getColor(widget.cpuUsage)
            anchors.verticalCenter: parent.verticalCenter
        }

        // Small separator
        Rectangle {
            width: 1
            height: 12
            radius: 0.5
            color: M3Theme.m3OutlineVariant
            anchors.verticalCenter: parent.verticalCenter
            opacity: 0.4
        }

        // RAM
        Text {
            text: "memory"
            font.family: "Material Symbols Outlined"
            font.pixelSize: 14
            color: widget.getColor(widget.ramUsage)
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: widget.ramUsage + "%"
            font.family: M3Theme.fontFamily
            font.pixelSize: 12
            font.weight: Font.Medium
            color: widget.getColor(widget.ramUsage)
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    // Mouse Interaction
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: widget.clicked()
    }

    // Tooltip on Hover
    Rectangle {
        id: tooltip
        visible: hovered && !isOpen

        anchors.top: parent.bottom
        anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter

        width: tooltipContent.width + 20
        height: tooltipContent.height + 16
        radius: 12

        color: M3Theme.m3SurfaceContainerHighest
        border.color: M3Theme.m3OutlineVariant
        border.width: 1

        opacity: hovered ? 1 : 0
        scale: hovered ? 1 : 0.9

        Behavior on opacity { NumberAnimation { duration: M3Theme.animNormal } }
        Behavior on scale { NumberAnimation { duration: M3Theme.animNormal; easing.type: Easing.OutCubic } }

        Column {
            id: tooltipContent
            anchors.centerIn: parent
            spacing: 6

            // Stats row
            Row {
                spacing: 12
                anchors.horizontalCenter: parent.horizontalCenter

                // CPU
                Row {
                    spacing: 4

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: widget.getColor(widget.cpuUsage)
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "CPU " + widget.cpuUsage + "%"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                    }
                }

                // RAM
                Row {
                    spacing: 4

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: widget.getColor(widget.ramUsage)
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "RAM " + widget.ramUsedGB + "/" + widget.ramTotalGB + "GB"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                    }
                }
            }

            // Temperature if available
            Row {
                visible: widget.hasTemp
                spacing: 4
                anchors.horizontalCenter: parent.horizontalCenter

                Text {
                    text: "thermostat"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 12
                    color: widget.temperature > 70 ? widget.criticalColor : M3Theme.m3OnSurfaceVariant
                }

                Text {
                    text: widget.temperature + "°C"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 10
                    color: widget.temperature > 70 ? widget.criticalColor : M3Theme.m3OnSurfaceVariant
                }
            }
        }
    }

    // System Monitor Popup (optional)
    Loader {
        active: widget.includePopup
        sourceComponent: SystemMonitorPopup {
            isOpen: widget.isOpen
            barWindow: null
            anchorItem: widget
        }
    }
}
