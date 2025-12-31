import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import "../../../service" as Service

import "."
import "../../theme"
import "../../ui" as UI

// Material 3 System Monitor Popup - Bar-connected style
UI.PanelPopupBase {
    id: systemMonitorPopup

    // Popup dimensions - taller when showing top processes
    popupWidth: 360
    popupHeight: Service.SystemMonitorService.isHighLoad ? 694 : 530

    // Refresh top processes when opened and enable smart polling
    onOpened: {
        Service.SystemMonitorService.monitorVisible = true;
        Service.SystemMonitorService.refreshTopProcesses();
    }
    onClosed: {
        Service.SystemMonitorService.monitorVisible = false;
    }

    // Popup content
    content: ColumnLayout {
        anchors.fill: parent
        spacing: 16

        // Header
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Text {
                text: "monitoring"
                font.family: "Material Symbols Outlined"
                font.pixelSize: 24
                color: M3Theme.m3Primary
            }

            Text {
                text: "System Monitor"
                font.family: M3Theme.fontFamily
                font.pixelSize: 18
                font.weight: Font.Medium
                color: M3Theme.m3OnSurface
                Layout.fillWidth: true
            }

            // High load indicator
            Rectangle {
                visible: Service.SystemMonitorService.isHighLoad
                width: highLoadRow.implicitWidth + 12
                height: 24
                radius: 12
                color: M3Theme.m3ErrorContainer

                Row {
                    id: highLoadRow
                    anchors.centerIn: parent
                    spacing: 4

                    Text {
                        text: "warning"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 14
                        color: M3Theme.m3OnErrorContainer
                    }

                    Text {
                        text: "High Load"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 10
                        font.weight: Font.Medium
                        color: M3Theme.m3OnErrorContainer
                    }
                }
            }

            // Refresh button
            Rectangle {
                width: 32
                height: 32
                radius: 16
                color: refreshMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                Behavior on color {
                    ColorAnimation {
                        duration: M3Theme.animNormal
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "refresh"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 20
                    color: M3Theme.m3OnSurfaceVariant
                }

                MouseArea {
                    id: refreshMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        Service.SystemMonitorService.refresh();
                        Service.SystemMonitorService.refreshTopProcesses();
                    }
                }
            }
        }

        // CPU Section
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 140
            radius: 20
            color: M3Theme.m3SurfaceContainerHigh

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                // CPU Header
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Text {
                        text: "developer_board"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: Service.SystemMonitorService.getUsageColor(Service.SystemMonitorService.cpuUsage)
                    }

                    Text {
                        text: "CPU Usage"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                        Layout.fillWidth: true
                    }

                    Text {
                        text: Service.SystemMonitorService.cpuUsage + "%"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 20
                        font.weight: Font.Bold
                        color: Service.SystemMonitorService.getUsageColor(Service.SystemMonitorService.cpuUsage)
                    }
                }

                // CPU Progress Bar
                Rectangle {
                    Layout.fillWidth: true
                    height: 12
                    radius: 6
                    color: M3Theme.m3SurfaceVariant

                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: parent.width * (Service.SystemMonitorService.cpuUsage / 100)
                        radius: 6
                        color: Service.SystemMonitorService.getUsageColor(Service.SystemMonitorService.cpuUsage)

                        Behavior on width {
                            NumberAnimation {
                                duration: M3Theme.animVerySlow
                                easing.type: Easing.OutCubic
                            }
                        }

                        Behavior on color {
                            ColorAnimation {
                                duration: M3Theme.animVerySlow
                            }
                        }
                    }
                }

                // CPU Status
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: {
                            if (Service.SystemMonitorService.cpuUsage >= 90)
                                return "#f87171";
                            if (Service.SystemMonitorService.cpuUsage >= 75)
                                return "#fb923c";
                            if (Service.SystemMonitorService.cpuUsage >= 50)
                                return "#fbbf24";
                            return "#4ade80";
                        }
                    }

                    Text {
                        text: {
                            if (Service.SystemMonitorService.cpuUsage >= 90)
                                return "Critical Load";
                            if (Service.SystemMonitorService.cpuUsage >= 75)
                                return "High Load";
                            if (Service.SystemMonitorService.cpuUsage >= 50)
                                return "Medium Load";
                            return "Normal";
                        }
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    // Temperature (if available)
                    Text {
                        visible: Service.SystemMonitorService.hasTemperature
                        text: Service.SystemMonitorService.temperature + "°C"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: Service.SystemMonitorService.temperature >= 80 ? "#f87171" : M3Theme.m3OnSurfaceVariant
                    }
                }
            }
        }

        // RAM Section
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 140
            radius: 20
            color: M3Theme.m3SurfaceContainerHigh

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                // RAM Header
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Text {
                        text: "memory"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: Service.SystemMonitorService.getUsageColor(Service.SystemMonitorService.ramUsage)
                    }

                    Text {
                        text: "RAM Usage"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                        Layout.fillWidth: true
                    }

                    Text {
                        text: Service.SystemMonitorService.ramUsage + "%"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 20
                        font.weight: Font.Bold
                        color: Service.SystemMonitorService.getUsageColor(Service.SystemMonitorService.ramUsage)
                    }
                }

                // RAM Progress Bar
                Rectangle {
                    Layout.fillWidth: true
                    height: 12
                    radius: 6
                    color: M3Theme.m3SurfaceVariant

                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: parent.width * (Service.SystemMonitorService.ramUsage / 100)
                        radius: 6
                        color: Service.SystemMonitorService.getUsageColor(Service.SystemMonitorService.ramUsage)

                        Behavior on width {
                            NumberAnimation {
                                duration: M3Theme.animVerySlow
                                easing.type: Easing.OutCubic
                            }
                        }

                        Behavior on color {
                            ColorAnimation {
                                duration: M3Theme.animVerySlow
                            }
                        }
                    }
                }

                // RAM Details
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: {
                            if (Service.SystemMonitorService.ramUsage >= 90)
                                return "#f87171";
                            if (Service.SystemMonitorService.ramUsage >= 75)
                                return "#fb923c";
                            if (Service.SystemMonitorService.ramUsage >= 50)
                                return "#fbbf24";
                            return "#4ade80";
                        }
                    }

                    Text {
                        text: Service.SystemMonitorService.ramUsedGB + " GB / " + Service.SystemMonitorService.ramTotalGB + " GB"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: {
                            var available = Service.SystemMonitorService.ramTotalGB - Service.SystemMonitorService.ramUsedGB;
                            return available + " GB free";
                        }
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }
            }
        }

        // Top Processes Section (when high load)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: topProcessesCol.implicitHeight + 24
            radius: 16
            color: Service.SystemMonitorService.isHighLoad ? M3Theme.m3ErrorContainer : M3Theme.m3PrimaryContainer
            visible: Service.SystemMonitorService.isHighLoad || !Service.SystemMonitorService.isHighLoad // Always visible, content changes

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animMedium
                }
            }

            ColumnLayout {
                id: topProcessesCol
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                // Header
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: Service.SystemMonitorService.isHighLoad ? "trending_up" : "info"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 18
                        color: Service.SystemMonitorService.isHighLoad ? M3Theme.m3OnErrorContainer : M3Theme.m3OnPrimaryContainer
                    }

                    Text {
                        text: Service.SystemMonitorService.isHighLoad ? "Top Processes" : "Widget Guide"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: Service.SystemMonitorService.isHighLoad ? M3Theme.m3OnErrorContainer : M3Theme.m3OnPrimaryContainer
                        Layout.fillWidth: true
                    }
                }

                // Top CPU Processes (when high load)
                ColumnLayout {
                    visible: Service.SystemMonitorService.isHighLoad && Service.SystemMonitorService.topCpuProcesses.length > 0
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        text: "CPU"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 10
                        font.weight: Font.Medium
                        color: M3Theme.m3OnErrorContainer
                        opacity: 0.7
                    }

                    Repeater {
                        model: Service.SystemMonitorService.topCpuProcesses

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: modelData.name
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 11
                                color: M3Theme.m3OnErrorContainer
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                width: 40
                                height: 16
                                radius: 8
                                color: Qt.rgba(0, 0, 0, 0.15)

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.cpu + "%"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 9
                                    font.weight: Font.Medium
                                    color: M3Theme.m3OnErrorContainer
                                }
                            }
                        }
                    }
                }

                // Divider between CPU and RAM processes
                Rectangle {
                    visible: Service.SystemMonitorService.isHighLoad && Service.SystemMonitorService.topCpuProcesses.length > 0 && Service.SystemMonitorService.topRamProcesses.length > 0
                    Layout.fillWidth: true
                    height: 1
                    color: M3Theme.m3OnErrorContainer
                    opacity: 0.2
                }

                // Top RAM Processes (when high load)
                ColumnLayout {
                    visible: Service.SystemMonitorService.isHighLoad && Service.SystemMonitorService.topRamProcesses.length > 0
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        text: "Memory"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 10
                        font.weight: Font.Medium
                        color: M3Theme.m3OnErrorContainer
                        opacity: 0.7
                    }

                    Repeater {
                        model: Service.SystemMonitorService.topRamProcesses

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: modelData.name
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 11
                                color: M3Theme.m3OnErrorContainer
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                width: 40
                                height: 16
                                radius: 8
                                color: Qt.rgba(0, 0, 0, 0.15)

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.ram + "%"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 9
                                    font.weight: Font.Medium
                                    color: M3Theme.m3OnErrorContainer
                                }
                            }
                        }
                    }
                }

                // Widget Guide (when normal load)
                ColumnLayout {
                    visible: !Service.SystemMonitorService.isHighLoad
                    Layout.fillWidth: true
                    spacing: 8

                    // Legend items
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 16

                        RowLayout {
                            spacing: 6

                            Canvas {
                                width: 24
                                height: 24

                                onPaint: {
                                    var ctx = getContext("2d");
                                    ctx.reset();
                                    ctx.lineWidth = 3;
                                    ctx.lineCap = "round";

                                    // Outer ring
                                    ctx.strokeStyle = M3Theme.m3OnPrimaryContainer;
                                    ctx.globalAlpha = 0.3;
                                    ctx.beginPath();
                                    ctx.arc(12, 12, 9, 0, 2 * Math.PI);
                                    ctx.stroke();

                                    ctx.globalAlpha = 1.0;
                                    ctx.beginPath();
                                    ctx.arc(12, 12, 9, -Math.PI / 2, Math.PI / 2);
                                    ctx.stroke();
                                }
                            }

                            Text {
                                text: "Outer = RAM"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 11
                                color: M3Theme.m3OnPrimaryContainer
                            }
                        }

                        RowLayout {
                            spacing: 6

                            Canvas {
                                width: 24
                                height: 24

                                onPaint: {
                                    var ctx = getContext("2d");
                                    ctx.reset();
                                    ctx.lineWidth = 3;
                                    ctx.lineCap = "round";

                                    // Inner ring
                                    ctx.strokeStyle = M3Theme.m3OnPrimaryContainer;
                                    ctx.globalAlpha = 0.3;
                                    ctx.beginPath();
                                    ctx.arc(12, 12, 5, 0, 2 * Math.PI);
                                    ctx.stroke();

                                    ctx.globalAlpha = 1.0;
                                    ctx.beginPath();
                                    ctx.arc(12, 12, 5, -Math.PI / 2, 0);
                                    ctx.stroke();
                                }
                            }

                            Text {
                                text: "Inner = CPU"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 11
                                color: M3Theme.m3OnPrimaryContainer
                            }
                        }
                    }

                    Text {
                        text: "Ring colors: Green (0-50%) • Yellow (50-75%) • Orange (75-90%) • Red (90-100%)"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 10
                        color: M3Theme.m3OnPrimaryContainer
                        opacity: 0.8
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
            }
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
