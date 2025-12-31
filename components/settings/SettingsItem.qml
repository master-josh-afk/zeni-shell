import QtQuick
import QtQuick.Layouts

import "."
import "../theme"

// Material 3 Settings Item (clickable row)
Rectangle {
    id: item

    property string label: ""
    property string description: ""
    property string icon: ""
    property bool showChevron: true

    signal clicked

    Layout.fillWidth: true
    implicitHeight: 56

    color: mouseArea.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
    radius: 14

    Behavior on color {
        ColorAnimation {
            duration: M3Theme.animNormal
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 12

        // Icon
        Item {
            Layout.preferredWidth: 24
            Layout.preferredHeight: 24
            Layout.alignment: Qt.AlignVCenter
            visible: item.icon !== ""

            Text {
                anchors.centerIn: parent
                text: item.icon
                font.family: "Material Symbols Outlined"
                font.pixelSize: 24
                color: M3Theme.m3OnSurfaceVariant
            }
        }

        // Labels
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 2

            Item {
                Layout.fillHeight: true
            }

            Text {
                Layout.fillWidth: true
                text: item.label
                font.family: M3Theme.fontFamily
                font.pixelSize: 14
                font.weight: Font.Medium
                color: M3Theme.m3OnSurface
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: item.description !== ""
                text: item.description
                font.family: M3Theme.fontFamily
                font.pixelSize: 12
                color: M3Theme.m3OnSurfaceVariant
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            Item {
                Layout.fillHeight: true
            }
        }

        // Chevron
        Item {
            Layout.preferredWidth: 20
            Layout.preferredHeight: 20
            Layout.alignment: Qt.AlignVCenter
            visible: item.showChevron

            Text {
                anchors.centerIn: parent
                text: "chevron_right"
                font.family: "Material Symbols Outlined"
                font.pixelSize: 20
                color: M3Theme.m3OnSurfaceVariant
                opacity: 0.6
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: item.clicked()
    }
}
