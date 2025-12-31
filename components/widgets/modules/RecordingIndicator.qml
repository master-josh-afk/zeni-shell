import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../../service" as Service

Rectangle {
    id: recordingIndicator

    property bool isRecording: Service.ScreenRecorderService.isRecording
    signal clicked

    visible: isRecording
    width: indicatorRow.implicitWidth + 16
    height: 32
    radius: 16
    color: recordMA.containsMouse ? Qt.darker(M3Theme.m3ErrorContainer, 1.1) : M3Theme.m3ErrorContainer
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined

    Behavior on color { ColorAnimation { duration: M3Theme.animNormal } }

    Row {
        id: indicatorRow
        anchors.centerIn: parent
        spacing: 6

        // Pulsing red dot
        Rectangle {
            width: 10
            height: 10
            radius: 5
            color: M3Theme.m3Error
            anchors.verticalCenter: parent.verticalCenter

            SequentialAnimation on opacity {
                running: isRecording
                loops: Animation.Infinite
                NumberAnimation { to: 0.4; duration: 500 }
                NumberAnimation { to: 1; duration: 500 }
            }
        }

        // Duration text
        Text {
            text: Service.ScreenRecorderService.formatDuration(Service.ScreenRecorderService.recordingDuration)
            font.family: M3Theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.Medium
            color: M3Theme.m3OnErrorContainer
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: recordMA
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: recordingIndicator.clicked()
    }
}
