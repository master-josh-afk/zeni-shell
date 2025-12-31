import QtQuick
import QtQuick.Layouts

import "."
import "../theme"

// Material 3 Settings Toggle Item
Rectangle {
    id: toggle

    property string label: ""
    property string description: ""
    property string icon: ""
    property bool checked: false

    signal toggled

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
        spacing: 16

        // Icon
        Item {
            Layout.preferredWidth: 24
            Layout.preferredHeight: 24
            Layout.alignment: Qt.AlignVCenter
            visible: toggle.icon !== ""

            Text {
                anchors.centerIn: parent
                text: toggle.icon
                font.family: "Material Symbols Outlined"
                font.pixelSize: 24
                color: M3Theme.m3OnSurfaceVariant
            }
        }

        // Spacer when no icon to maintain alignment
        Item {
            Layout.preferredWidth: 24
            visible: toggle.icon === ""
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
                text: toggle.label
                font.family: M3Theme.fontFamily
                font.pixelSize: 14
                font.weight: Font.Medium
                color: M3Theme.m3OnSurface
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: toggle.description !== ""
                text: toggle.description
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

        // M3 Switch
        Rectangle {
            id: switchTrack
            Layout.preferredWidth: 52
            Layout.preferredHeight: 32
            Layout.alignment: Qt.AlignVCenter
            radius: 16

            color: toggle.checked ? M3Theme.m3Primary : M3Theme.m3SurfaceVariant
            border.width: toggle.checked ? 0 : 2
            border.color: M3Theme.m3Outline

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animMedium
                }
            }

            // Switch thumb
            Rectangle {
                id: switchThumb
                width: toggle.checked ? 24 : 16
                height: toggle.checked ? 24 : 16
                radius: width / 2

                anchors.verticalCenter: parent.verticalCenter
                x: toggle.checked ? (parent.width - width - 4) : 4

                color: toggle.checked ? M3Theme.m3OnPrimary : M3Theme.m3Outline

                Behavior on x {
                    NumberAnimation {
                        duration: M3Theme.animMedium
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on width {
                    NumberAnimation {
                        duration: M3Theme.animMedium
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on height {
                    NumberAnimation {
                        duration: M3Theme.animMedium
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on color {
                    ColorAnimation {
                        duration: M3Theme.animMedium
                    }
                }

                // Check icon when on
                Text {
                    anchors.centerIn: parent
                    text: "check"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 14
                    color: M3Theme.m3Primary
                    opacity: toggle.checked ? 1 : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: M3Theme.animNormal
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: toggle.toggled()
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        anchors.rightMargin: 60
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: toggle.toggled()
    }
}
