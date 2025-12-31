import QtQuick
import "../../theme"
import "../../../service" as Service

// M3 Clean Clock Widget - Time only, hover expands to show date
Item {
    id: clockWidget

    property bool isOpen: false
    property bool isHovered: clockMA.containsMouse
    signal clicked

    // Use SettingsService for proper 24h format support
    readonly property bool use24h: Service.SettingsService.use24HourFormat
    property date currentTime: new Date()

    // Formatted strings
    readonly property string timeString: {
        var hours = currentTime.getHours();
        var minutes = currentTime.getMinutes();
        var ampm = "";
        
        if (!use24h) {
            ampm = hours >= 12 ? " PM" : " AM";
            hours = hours % 12;
            if (hours === 0) hours = 12;
        }
        
        var h = use24h && hours < 10 ? "0" + hours : hours.toString();
        var m = minutes < 10 ? "0" + minutes : minutes.toString();
        return h + ":" + m + ampm;
    }
    
    readonly property string dateString: Qt.formatDateTime(currentTime, "ddd, MMM d")

    implicitWidth: container.width
    implicitHeight: 28

    // Update time every second
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: currentTime = new Date()
    }

    Rectangle {
        id: container
        width: contentRow.width + 24
        height: 28
        radius: 14
        anchors.verticalCenter: parent.verticalCenter
        color: isOpen ? M3Theme.m3SecondaryContainer : (isHovered ? M3Theme.m3SurfaceContainerHighest : (Service.SettingsService.showWidgetBackground ? M3Theme.m3SurfaceContainerHigh : "transparent"))
        border.width: Service.SettingsService.showWidgetBackground ? 1 : 0
        border.color: Service.SettingsService.showWidgetBackground ? M3Theme.m3OutlineVariant : "transparent"

        Behavior on width {
            NumberAnimation { 
                duration: 250
                easing.type: Easing.OutCubic 
            }
        }

        Behavior on color {
            ColorAnimation { duration: 150 }
        }

        Row {
            id: contentRow
            anchors.centerIn: parent
            spacing: isHovered ? 8 : 0

            // Time (always visible)
            Text {
                id: timeText
                text: clockWidget.timeString
                color: clockWidget.isOpen ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface
                font.family: M3Theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
                anchors.verticalCenter: parent.verticalCenter
                
                // Ensure text doesn't get clipped
                elide: Text.ElideNone
                width: implicitWidth
            }

            // Separator dot (animated)
            Text {
                text: "•"
                color: M3Theme.m3Primary
                font.pixelSize: 10
                anchors.verticalCenter: parent.verticalCenter
                opacity: isHovered ? 1 : 0
                scale: isHovered ? 1 : 0.5
                width: isHovered ? implicitWidth : 0

                Behavior on opacity {
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }
                Behavior on scale {
                    NumberAnimation { duration: 200; easing.type: Easing.OutBack }
                }
                Behavior on width {
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }
            }

            // Date (slides in on hover)
            Text {
                id: dateText
                text: clockWidget.dateString
                color: clockWidget.isOpen ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant
                font.family: M3Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
                anchors.verticalCenter: parent.verticalCenter
                opacity: isHovered ? 1 : 0
                width: isHovered ? implicitWidth : 0

                Behavior on opacity {
                    NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
                }
                Behavior on width {
                    NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
                }
            }
        }

        MouseArea {
            id: clockMA
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: clockWidget.clicked()
        }

        scale: clockMA.pressed ? 0.96 : 1.0
        Behavior on scale {
            NumberAnimation { duration: 100; easing.type: Easing.OutCubic }
        }
    }
}
