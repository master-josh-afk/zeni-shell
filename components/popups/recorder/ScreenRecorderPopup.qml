import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland

import "../../theme"
import "../../../service" as Service

PanelWindow {
    id: recorderPopup

    property var screen
    property bool isOpen: false

    visible: isOpen
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }

    color: "transparent"

    function open() { isOpen = true }
    function close() { isOpen = false }
    function toggle() { isOpen = !isOpen }

    Shortcut {
        sequence: "Escape"
        onActivated: recorderPopup.close()
    }

    // Background overlay
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.6)

        MouseArea {
            anchors.fill: parent
            onClicked: recorderPopup.close()
        }

        // Main card
        Rectangle {
            id: card
            anchors.centerIn: parent
            width: 340
            height: contentColumn.implicitHeight + 48
            color: M3Theme.m3SurfaceContainer
            radius: 28

            scale: recorderPopup.isOpen ? 1 : 0.9
            opacity: recorderPopup.isOpen ? 1 : 0

            Behavior on scale { NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutBack } }
            Behavior on opacity { NumberAnimation { duration: M3Theme.animNormal } }
            Behavior on height { NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic } }

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: contentColumn
                anchors.fill: parent
                anchors.margins: 24
                spacing: 20

                // Header
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 16

                    Rectangle {
                        width: 56
                        height: 56
                        radius: 28
                        color: Service.ScreenRecorderService.isRecording ? M3Theme.m3ErrorContainer : M3Theme.m3PrimaryContainer

                        Text {
                            anchors.centerIn: parent
                            text: Service.ScreenRecorderService.isRecording ? "stop_circle" : "videocam"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 28
                            color: Service.ScreenRecorderService.isRecording ? M3Theme.m3OnErrorContainer : M3Theme.m3OnPrimaryContainer
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        Text {
                            text: Service.ScreenRecorderService.isRecording ? "Recording" : "Screen Recorder"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 22
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurface
                        }

                        Text {
                            text: Service.ScreenRecorderService.isRecording 
                                ? Service.ScreenRecorderService.formatDuration(Service.ScreenRecorderService.recordingDuration)
                                : "GPU accelerated"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            color: Service.ScreenRecorderService.isRecording ? M3Theme.m3Error : M3Theme.m3OnSurfaceVariant
                        }
                    }
                }

                // Recording view
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 16
                    visible: Service.ScreenRecorderService.isRecording

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 56
                        radius: 28
                        color: stopArea.containsMouse ? Qt.darker(M3Theme.m3Error, 1.1) : M3Theme.m3Error

                        Row {
                            anchors.centerIn: parent
                            spacing: 8

                            Text {
                                text: "stop"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 24
                                color: M3Theme.m3OnError
                            }

                            Text {
                                text: "Stop Recording"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 16
                                font.weight: Font.Medium
                                color: M3Theme.m3OnError
                            }
                        }

                        MouseArea {
                            id: stopArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Service.ScreenRecorderService.stopRecording()
                                recorderPopup.close()
                            }
                        }
                    }
                }

                // Pre-recording view
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 16
                    visible: !Service.ScreenRecorderService.isRecording

                    // Record buttons
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        // Full screen button
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 88
                            radius: 20
                            color: fullArea.containsMouse ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainerHigh

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 8

                                Text {
                                    text: "monitor"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 36
                                    color: fullArea.containsMouse ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                                    Layout.alignment: Qt.AlignHCenter
                                }

                                Text {
                                    text: "Full Screen"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 14
                                    font.weight: Font.Medium
                                    color: fullArea.containsMouse ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurface
                                    Layout.alignment: Qt.AlignHCenter
                                }
                            }

                            MouseArea {
                                id: fullArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Service.ScreenRecorderService.startRecording()
                                    recorderPopup.close()
                                }
                            }
                        }

                        // Region button
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 88
                            radius: 20
                            color: regionArea.containsMouse ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainerHigh

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 8

                                Text {
                                    text: "crop"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 36
                                    color: regionArea.containsMouse ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                                    Layout.alignment: Qt.AlignHCenter
                                }

                                Text {
                                    text: "Region"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 14
                                    font.weight: Font.Medium
                                    color: regionArea.containsMouse ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurface
                                    Layout.alignment: Qt.AlignHCenter
                                }
                            }

                            MouseArea {
                                id: regionArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    recorderPopup.close()
                                    Service.ScreenRecorderService.startRegionRecording()
                                }
                            }
                        }
                    }

                    // Settings
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: settingsCol.implicitHeight + 24
                        radius: 16
                        color: M3Theme.m3SurfaceContainerHigh

                        ColumnLayout {
                            id: settingsCol
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 0

                            // Audio toggle
                            RowLayout {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44
                                spacing: 12

                                Text {
                                    text: Service.ScreenRecorderService.recordAudio ? "volume_up" : "volume_off"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 22
                                    color: M3Theme.m3OnSurfaceVariant
                                }

                                Text {
                                    text: "Audio"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 14
                                    color: M3Theme.m3OnSurface
                                    Layout.fillWidth: true
                                }

                                Rectangle {
                                    width: 52
                                    height: 32
                                    radius: 16
                                    color: Service.ScreenRecorderService.recordAudio ? M3Theme.m3Primary : M3Theme.m3SurfaceContainerHighest

                                    Rectangle {
                                        width: 24
                                        height: 24
                                        radius: 12
                                        anchors.verticalCenter: parent.verticalCenter
                                        x: Service.ScreenRecorderService.recordAudio ? parent.width - width - 4 : 4
                                        color: Service.ScreenRecorderService.recordAudio ? M3Theme.m3OnPrimary : M3Theme.m3Outline
                                        Behavior on x { NumberAnimation { duration: M3Theme.animNormal } }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Service.ScreenRecorderService.setRecordAudio(!Service.ScreenRecorderService.recordAudio)
                                    }
                                }
                            }

                            // Cursor toggle
                            RowLayout {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44
                                spacing: 12

                                Text {
                                    text: "mouse"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 22
                                    color: M3Theme.m3OnSurfaceVariant
                                }

                                Text {
                                    text: "Cursor"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 14
                                    color: M3Theme.m3OnSurface
                                    Layout.fillWidth: true
                                }

                                Rectangle {
                                    width: 52
                                    height: 32
                                    radius: 16
                                    color: Service.ScreenRecorderService.showCursor ? M3Theme.m3Primary : M3Theme.m3SurfaceContainerHighest

                                    Rectangle {
                                        width: 24
                                        height: 24
                                        radius: 12
                                        anchors.verticalCenter: parent.verticalCenter
                                        x: Service.ScreenRecorderService.showCursor ? parent.width - width - 4 : 4
                                        color: Service.ScreenRecorderService.showCursor ? M3Theme.m3OnPrimary : M3Theme.m3Outline
                                        Behavior on x { NumberAnimation { duration: M3Theme.animNormal } }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Service.ScreenRecorderService.setShowCursor(!Service.ScreenRecorderService.showCursor)
                                    }
                                }
                            }

                            // FPS selector
                            RowLayout {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44
                                spacing: 12

                                Text {
                                    text: "speed"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 22
                                    color: M3Theme.m3OnSurfaceVariant
                                }

                                Text {
                                    text: "FPS"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 14
                                    color: M3Theme.m3OnSurface
                                }

                                Item { Layout.fillWidth: true }

                                Row {
                                    spacing: 8

                                    Repeater {
                                        model: [30, 60]

                                        Rectangle {
                                            width: 48
                                            height: 32
                                            radius: 16
                                            color: Service.ScreenRecorderService.fps === modelData 
                                                ? M3Theme.m3Primary 
                                                : (fpsArea.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent")

                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData.toString()
                                                font.family: M3Theme.fontFamily
                                                font.pixelSize: 14
                                                font.weight: Font.Medium
                                                color: Service.ScreenRecorderService.fps === modelData ? M3Theme.m3OnPrimary : M3Theme.m3OnSurface
                                            }

                                            MouseArea {
                                                id: fpsArea
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: Service.ScreenRecorderService.setFps(modelData)
                                            }
                                        }
                                    }
                                }
                            }

                            // Quality selector
                            RowLayout {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44
                                spacing: 12

                                Text {
                                    text: "high_quality"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 22
                                    color: M3Theme.m3OnSurfaceVariant
                                }

                                Text {
                                    text: "Quality"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 14
                                    color: M3Theme.m3OnSurface
                                }

                                Item { Layout.fillWidth: true }

                                Row {
                                    spacing: 6

                                    Repeater {
                                        model: [
                                            { value: "medium", label: "M" },
                                            { value: "high", label: "H" },
                                            { value: "very_high", label: "VH" },
                                            { value: "ultra", label: "U" }
                                        ]

                                        Rectangle {
                                            width: 36
                                            height: 32
                                            radius: 16
                                            color: Service.ScreenRecorderService.quality === modelData.value 
                                                ? M3Theme.m3Primary 
                                                : (qualityArea.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent")

                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData.label
                                                font.family: M3Theme.fontFamily
                                                font.pixelSize: 12
                                                font.weight: Font.Medium
                                                color: Service.ScreenRecorderService.quality === modelData.value ? M3Theme.m3OnPrimary : M3Theme.m3OnSurface
                                            }

                                            MouseArea {
                                                id: qualityArea
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: Service.ScreenRecorderService.setQuality(modelData.value)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Last recording
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 52
                        radius: 16
                        color: M3Theme.m3SurfaceContainerHigh
                        visible: Service.ScreenRecorderService.lastRecording !== ""

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 8
                            spacing: 12

                            Text {
                                text: "movie"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 22
                                color: M3Theme.m3Primary
                            }

                            Text {
                                text: Service.ScreenRecorderService.lastRecording.split("/").pop()
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 13
                                color: M3Theme.m3OnSurface
                                elide: Text.ElideMiddle
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                width: 36
                                height: 36
                                radius: 18
                                color: playArea.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: "play_arrow"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 22
                                    color: M3Theme.m3Primary
                                }

                                MouseArea {
                                    id: playArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Service.ScreenRecorderService.playLastRecording()
                                }
                            }

                            Rectangle {
                                width: 36
                                height: 36
                                radius: 18
                                color: folderArea.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: "folder"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 22
                                    color: M3Theme.m3OnSurfaceVariant
                                }

                                MouseArea {
                                    id: folderArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Service.ScreenRecorderService.openRecordingsFolder()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
