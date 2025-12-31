import QtQuick
import QtQuick.Layouts

import "."
import "../theme"

// Material 3 Settings Slider Item
Rectangle {
    id: sliderItem

    property string label: ""
    property string icon: ""
    property real value: 50
    property real from: 0
    property real to: 100
    property int decimals: 0
    property string suffix: "%"

    signal moved(real val)

    Layout.fillWidth: true
    implicitHeight: 56

    color: "transparent"
    radius: 14

    readonly property real normalizedValue: (value - from) / (to - from)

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
            visible: sliderItem.icon !== ""

            Text {
                anchors.centerIn: parent
                text: sliderItem.icon
                font.family: "Material Symbols Outlined"
                font.pixelSize: 24
                color: M3Theme.m3OnSurfaceVariant
            }
        }

        // Spacer when no icon to maintain alignment
        Item {
            Layout.preferredWidth: 24
            visible: sliderItem.icon === ""
        }

        // Label
        Text {
            Layout.preferredWidth: 100
            Layout.alignment: Qt.AlignVCenter
            text: sliderItem.label
            font.family: M3Theme.fontFamily
            font.pixelSize: 14
            font.weight: Font.Medium
            color: M3Theme.m3OnSurface
            elide: Text.ElideRight
        }

        // Slider track
        Rectangle {
            id: sliderTrack
            Layout.fillWidth: true
            Layout.preferredHeight: 8
            Layout.alignment: Qt.AlignVCenter
            radius: 4
            color: M3Theme.m3SurfaceVariant

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: Math.max(8, parent.width * sliderItem.normalizedValue)
                radius: 4
                color: M3Theme.m3Primary

                Behavior on width {
                    NumberAnimation {
                        duration: 50
                    }
                }
            }

            Rectangle {
                id: thumb
                width: 20
                height: 20
                radius: 10
                x: Math.max(0, Math.min(parent.width - width, (parent.width - width) * sliderItem.normalizedValue))
                anchors.verticalCenter: parent.verticalCenter
                color: M3Theme.m3Primary
                border.width: 2
                border.color: M3Theme.m3OnPrimary

                scale: sliderMA.pressed ? 1.2 : (sliderMA.containsMouse ? 1.1 : 1.0)

                Behavior on scale {
                    NumberAnimation {
                        duration: M3Theme.animFast
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on x {
                    enabled: !sliderMA.pressed
                    NumberAnimation {
                        duration: 50
                    }
                }
            }

            MouseArea {
                id: sliderMA
                anchors.fill: parent
                anchors.margins: -10
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onPressed: function (mouse) {
                    updateValue(mouse);
                }
                onPositionChanged: function (mouse) {
                    if (pressed)
                        updateValue(mouse);
                }

                function updateValue(mouse) {
                    var normalized = Math.max(0, Math.min(1, mouse.x / sliderTrack.width));
                    var newVal = sliderItem.from + normalized * (sliderItem.to - sliderItem.from);

                    if (sliderItem.decimals > 0) {
                        var factor = Math.pow(10, sliderItem.decimals);
                        newVal = Math.round(newVal * factor) / factor;
                    } else {
                        newVal = Math.round(newVal);
                    }

                    if (newVal !== sliderItem.value) {
                        sliderItem.value = newVal;
                        sliderItem.moved(newVal);
                    }
                }
            }
        }

        // Value display
        Text {
            Layout.preferredWidth: 44
            Layout.alignment: Qt.AlignVCenter
            horizontalAlignment: Text.AlignRight
            text: {
                if (sliderItem.decimals > 0) {
                    return sliderItem.value.toFixed(sliderItem.decimals) + sliderItem.suffix;
                } else {
                    return Math.round(sliderItem.value) + sliderItem.suffix;
                }
            }
            font.family: M3Theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.Medium
            color: M3Theme.m3Primary
        }
    }
}
