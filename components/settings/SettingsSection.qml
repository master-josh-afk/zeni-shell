import QtQuick
import QtQuick.Layouts

import "."
import "../theme"

// Material 3 Settings Section Container
Rectangle {
    id: section

    property string title: ""
    property string icon: ""
    default property alias content: contentColumn.children

    Layout.fillWidth: true
    implicitHeight: sectionColumn.implicitHeight + 24

    color: M3Theme.m3SurfaceContainerHigh
    radius: 20

    ColumnLayout {
        id: sectionColumn
        anchors.fill: parent
        anchors.margins: 12
        spacing: 4

        // Section Header
        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: 8
            spacing: 10

            Rectangle {
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                Layout.alignment: Qt.AlignVCenter
                radius: 10
                color: M3Theme.m3PrimaryContainer
                visible: section.icon !== ""

                Text {
                    anchors.centerIn: parent
                    text: section.icon
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 18
                    color: M3Theme.m3OnPrimaryContainer
                }
            }

            Text {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                text: section.title
                font.family: M3Theme.fontFamily
                font.pixelSize: 14
                font.weight: Font.DemiBold
                color: M3Theme.m3OnSurface
                elide: Text.ElideRight
            }
        }

        // Content
        ColumnLayout {
            id: contentColumn
            Layout.fillWidth: true
            spacing: 2
        }
    }
}
