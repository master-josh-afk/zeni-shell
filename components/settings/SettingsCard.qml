import QtQuick
import QtQuick.Layouts

import "."
import "../theme"

// Material 3 Settings Card - groups related settings
Rectangle {
    id: card

    property string title: ""
    default property alias content: contentColumn.data

    Layout.fillWidth: true
    implicitHeight: cardColumn.implicitHeight + 32

    color: M3Theme.m3SurfaceContainerHigh
    radius: 20

    ColumnLayout {
        id: cardColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: 4
        anchors.rightMargin: 4
        anchors.topMargin: 16
        spacing: 4

        // Card Title
        Text {
            visible: card.title !== ""
            text: card.title.toUpperCase()
            font.family: M3Theme.fontFamily
            font.pixelSize: 12
            font.weight: Font.DemiBold
            font.letterSpacing: 0.5
            color: M3Theme.m3Primary
            Layout.fillWidth: true
            Layout.leftMargin: 16
            Layout.bottomMargin: 4
            elide: Text.ElideRight
        }

        // Content
        ColumnLayout {
            id: contentColumn
            Layout.fillWidth: true
            spacing: 2
        }
    }
}
