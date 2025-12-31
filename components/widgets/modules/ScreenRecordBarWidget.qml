import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../../service" as Service

Item {
    id: root
    
    Component.onCompleted: console.log("ScreenRecordBarWidget loaded successfully")
    
    // Properties required by BarWidgetLoader/Islands
    property bool isOpen: false 
    signal clicked()

    property bool isRecording: Service.ScreenRecorderService.isRecording

    implicitWidth: isRecording ? recordingIndicator.implicitWidth : 32
    implicitHeight: 32

    // Smooth width transition
    Behavior on implicitWidth { NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic } }

    // 1. Idle State: Record Icon
    Rectangle {
        anchors.centerIn: parent
        width: 32
        height: 32
        radius: 16
        color: idleMouseArea.containsMouse ? M3Theme.m3SurfaceContainerHighest : (Service.SettingsService.showWidgetBackground ? M3Theme.m3SurfaceContainerHigh : "transparent")
        border.width: Service.SettingsService.showWidgetBackground ? 1 : 0
        border.color: Service.SettingsService.showWidgetBackground ? M3Theme.m3OutlineVariant : "transparent"
        visible: !root.isRecording
        
        Behavior on color { ColorAnimation { duration: M3Theme.animNormal } }

        Text {
            anchors.centerIn: parent
            text: "screen_record"
            font.family: "Material Symbols Outlined"
            font.pixelSize: 20
            color: M3Theme.m3OnSurfaceVariant
        }

        MouseArea {
            id: idleMouseArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }

    // 2. Recording State: The active indicator
    // We can reuse the existing RecordingIndicator logic or copy it here for tighter integration
    Rectangle {
        id: recordingIndicator
        visible: root.isRecording
        anchors.centerIn: parent
        
        implicitWidth: indicatorRow.implicitWidth + 16
        width: implicitWidth
        height: 32
        radius: 16
        color: M3Theme.m3ErrorContainer
        border.width: 1
        border.color: M3Theme.m3OutlineVariant
        
        Row {
            id: indicatorRow
            anchors.centerIn: parent
            spacing: 6

            // Pulsing Dot
            Rectangle {
                width: 8
                height: 8
                radius: 4
                color: M3Theme.m3Error
                anchors.verticalCenter: parent.verticalCenter

                SequentialAnimation on opacity {
                    running: root.isRecording
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.4; duration: 600 }
                    NumberAnimation { to: 1.0; duration: 600 }
                }
            }

            // Time
            Text {
                text: Service.ScreenRecorderService.formatDuration(Service.ScreenRecorderService.recordingDuration)
                font.family: Service.SettingsService.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
                color: M3Theme.m3OnErrorContainer
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }
}
