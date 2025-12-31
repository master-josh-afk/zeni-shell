import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import "../../theme"
import "../../../service" as Service

PanelWindow {
    id: updatePopup

    property bool isOpen: false
    required property var screen
    property bool isGitInstall: false
    property bool isUpdating: false

    visible: isOpen

    // Check if this is a git installation
    Component.onCompleted: {
        gitCheckProcess.running = true;
    }

    Process {
        id: gitCheckProcess
        command: ["git", "-C", Quickshell.shellDir, "rev-parse", "--git-dir"]
        onExited: function(exitCode) {
            updatePopup.isGitInstall = (exitCode === 0);
            console.log("[UpdatePopup] Git install detected:", updatePopup.isGitInstall);
        }
    }

    Process {
        id: gitPullProcess
        command: ["git", "-C", Quickshell.shellDir, "pull"]
        onExited: function(exitCode) {
            updatePopup.isUpdating = false;
            if (exitCode === 0) {
                console.log("[UpdatePopup] Git pull successful, reloading...");
                updatePopup.close();
                Quickshell.reload();
            } else {
                console.error("[UpdatePopup] Git pull failed with code:", exitCode);
            }
        }
    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    Shortcut {
        sequence: "Escape"
        onActivated: updatePopup.close()
    }

    function open() {
        isOpen = true;
    }

    function close() {
        isOpen = false;
        Service.UpdateService.markVersionSeen();
    }

    // Dim background
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: updatePopup.isOpen ? 0.7 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: updatePopup.close()
        }
    }

    // Main popup container
    Rectangle {
        id: container
        anchors.centerIn: parent
        width: Math.min(parent.width - 80, 520)
        height: Math.min(parent.height - 100, contentColumn.implicitHeight + 48)
        color: M3Theme.m3Surface
        radius: 28

        scale: updatePopup.isOpen ? 1 : 0.9
        opacity: updatePopup.isOpen ? 1 : 0

        Behavior on scale {
            NumberAnimation {
                duration: M3Theme.animVerySlow
                easing.type: Easing.OutBack
                easing.overshoot: 1.1
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }

        // Border
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            radius: parent.radius
            border.color: M3Theme.m3OutlineVariant
            border.width: 1
            opacity: 0.5
        }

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
                    radius: 16
                    color: M3Theme.m3PrimaryContainer

                    Text {
                        anchors.centerIn: parent
                        text: "celebration"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 28
                        color: M3Theme.m3OnPrimaryContainer
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        text: "Update Available!"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 22
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                    }

                    Text {
                        text: "A new version of Zenith Shell is ready"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }

                // Close button
                Rectangle {
                    width: 40
                    height: 40
                    radius: 20
                    color: closeMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 22
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: closeMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: updatePopup.close()
                    }
                }
            }

            // Version comparison
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 64
                radius: 16
                color: M3Theme.m3SurfaceContainerHigh

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    // Current version
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: "Current"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        Text {
                            text: Service.UpdateService.currentVersion
                            font.family: "JetBrains Mono, monospace"
                            font.pixelSize: 16
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurface
                        }
                    }

                    // Arrow
                    Text {
                        text: "arrow_forward"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: M3Theme.m3Primary
                    }

                    // New version
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: "New"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        Text {
                            text: Service.GitHubService.latestVersion || "Unknown"
                            font.family: "JetBrains Mono, monospace"
                            font.pixelSize: 16
                            font.weight: Font.Bold
                            color: M3Theme.m3Primary
                        }
                    }
                }
            }

            // Release notes section
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 120
                Layout.maximumHeight: 200
                radius: 16
                color: M3Theme.m3SurfaceContainer
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "description"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 16
                            color: M3Theme.m3Primary
                        }

                        Text {
                            text: "What's New"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            color: M3Theme.m3Primary
                        }
                    }

                    Flickable {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        contentHeight: notesText.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                            contentItem: Rectangle {
                                implicitWidth: 4
                                radius: 2
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: 0.4
                            }
                        }

                        Text {
                            id: notesText
                            width: parent.width - 8
                            text: Service.GitHubService.releaseNotes || "No release notes available."
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 13
                            color: M3Theme.m3OnSurface
                            wrapMode: Text.WordWrap
                            lineHeight: 1.4
                        }
                    }
                }
            }

            // Action buttons
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                // Update Now button (only for git installs)
                Rectangle {
                    visible: updatePopup.isGitInstall
                    Layout.fillWidth: true
                    Layout.preferredHeight: 48
                    radius: 24
                    color: updateMA.containsMouse ? M3Theme.m3PrimaryContainer : M3Theme.m3Primary
                    opacity: updatePopup.isUpdating ? 0.7 : 1

                    Behavior on color { ColorAnimation { duration: 150 } }

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 8

                        Text {
                            text: updatePopup.isUpdating ? "sync" : "download"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: updateMA.containsMouse ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnPrimary

                            RotationAnimation on rotation {
                                running: updatePopup.isUpdating
                                loops: Animation.Infinite
                                from: 0
                                to: 360
                                duration: 1000
                            }
                        }

                        Text {
                            text: updatePopup.isUpdating ? "Updating..." : "Update Now"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: updateMA.containsMouse ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnPrimary
                        }
                    }

                    MouseArea {
                        id: updateMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: updatePopup.isUpdating ? Qt.BusyCursor : Qt.PointingHandCursor
                        enabled: !updatePopup.isUpdating
                        onClicked: {
                            updatePopup.isUpdating = true;
                            gitPullProcess.running = true;
                        }
                    }
                }

                // Dismiss button
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 48
                    radius: 24
                    color: dismissMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : M3Theme.m3SurfaceContainer

                    Behavior on color { ColorAnimation { duration: 150 } }

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 8

                        Text {
                            text: "check"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: M3Theme.m3OnSurface
                        }

                        Text {
                            text: "Dismiss"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurface
                        }
                    }

                    MouseArea {
                        id: dismissMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: updatePopup.close()
                    }
                }
            }
        }
    }
}
