import QtQuick
import "../../theme"

Rectangle {
    id: clipboardWidget

    property bool isOpen: false
    signal clicked

    width: 28
    height: 28
    radius: 14
    color: isOpen ? M3Theme.m3SecondaryContainer : (mouseArea.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh)
    border.width: 1
    border.color: M3Theme.m3OutlineVariant
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined

    Text {
        anchors.centerIn: parent
        text: "content_paste"
        font.family: "Material Symbols Outlined"
        font.pixelSize: 18
        color: clipboardWidget.isOpen ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: clipboardWidget.clicked()
    }
}
