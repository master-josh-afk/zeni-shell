import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../../service" as Service

Rectangle {
    id: batteryWidget

    property bool isOpen: false
    signal clicked

    width: batteryRow.implicitWidth + 16
    height: 32
    radius: 16
    color: isOpen ? M3Theme.m3SecondaryContainer : (batteryMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : (Service.SettingsService.showWidgetBackground ? M3Theme.m3SurfaceContainerHigh : "transparent"))
    border.width: Service.SettingsService.showWidgetBackground ? 1 : 0
    border.color: Service.SettingsService.showWidgetBackground ? M3Theme.m3OutlineVariant : "transparent"
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined

    property color batteryColor: {
        if (isOpen)
            return M3Theme.m3OnSecondaryContainer;
        if (Service.BatteryService.charging)
            return M3Theme.m3Primary;
        if (Service.BatteryService.percentage <= 20)
            return M3Theme.m3Error;
        return M3Theme.m3OnSurfaceVariant;
    }

    Row {
        id: batteryRow
        anchors.centerIn: parent
        spacing: 6

        // Custom battery icon
        Item {
            width: 24
            height: 14
            anchors.verticalCenter: parent.verticalCenter

            // Battery body
            Rectangle {
                id: batteryBody
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 20
                height: 12
                radius: 3
                color: "transparent"
                border.width: 1.5
                border.color: batteryWidget.batteryColor

                // Battery fill
                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.margins: 2
                    width: Math.max(0, (parent.width - 4) * (Service.BatteryService.percentage / 100))
                    radius: 1.5
                    color: batteryWidget.batteryColor

                    Behavior on width {
                        NumberAnimation {
                            duration: M3Theme.animVerySlow
                            easing.type: Easing.OutQuad
                        }
                    }
                }
            }

            // Battery tip
            Rectangle {
                anchors.left: batteryBody.right
                anchors.verticalCenter: parent.verticalCenter
                width: 3
                height: 6
                radius: 1
                color: batteryWidget.batteryColor
            }

            // Charging pulse animation overlay
            Rectangle {
                visible: Service.BatteryService.charging
                anchors.left: batteryBody.left
                anchors.top: batteryBody.top
                anchors.bottom: batteryBody.bottom
                anchors.margins: 2
                width: Math.max(0, (batteryBody.width - 4) * (Service.BatteryService.percentage / 100))
                radius: 1.5
                color: "transparent"
                border.width: 0

                Rectangle {
                    id: chargingPulse
                    anchors.fill: parent
                    radius: parent.radius
                    color: "#ffffff"
                    opacity: 0

                    SequentialAnimation on opacity {
                        running: Service.BatteryService.charging
                        loops: Animation.Infinite
                        NumberAnimation { to: 0.5; duration: 600; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 0; duration: 600; easing.type: Easing.InOutSine }
                    }
                }
            }
        }

        // Percentage text
        Text {
            text: Service.BatteryService.percentage + "%"
            font.family: M3Theme.fontFamily
            font.pixelSize: 11
            font.weight: Font.Medium
            color: batteryWidget.batteryColor
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: batteryMA
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: batteryWidget.clicked()
    }
}
