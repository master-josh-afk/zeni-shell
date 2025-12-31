import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import "../../../service" as Service
import "../../theme"

// WiFi Password Dialog - Uses PanelWindow for proper keyboard focus on Wayland
PanelWindow {
    id: dialog

    property string ssid: ""
    property var parentScreen: null

    signal submitted(string password)
    signal cancelled

    visible: ssid !== ""

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    screen: parentScreen
    color: "transparent"

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onVisibleChanged: {
        if (visible) {
            passwordInput.text = "";
            passwordInput.showPassword = false;
            focusTimer.restart();
        }
    }

    Timer {
        id: focusTimer
        interval: 50
        onTriggered: passwordInput.forceActiveFocus()
    }

    function open(networkSsid, scr) {
        parentScreen = scr;
        ssid = networkSsid;
    }

    function close() {
        ssid = "";
        cancelled();
    }

    // Dark backdrop
    Rectangle {
        anchors.fill: parent
        color: "#80000000"

        MouseArea {
            anchors.fill: parent
            onClicked: dialog.close()
        }
    }

    // Dialog card
    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 320
        height: contentColumn.implicitHeight + 40
        radius: 20
        color: M3Theme.m3SurfaceContainer
        border.width: 1
        border.color: M3Theme.m3OutlineVariant

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        ColumnLayout {
            id: contentColumn
            anchors.fill: parent
            anchors.margins: 20
            spacing: 16

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                // WiFi icon
                Rectangle {
                    width: 40
                    height: 40
                    radius: 20
                    color: Qt.alpha(M3Theme.m3Primary, 0.15)

                    Text {
                        anchors.centerIn: parent
                        text: "wifi"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3Primary
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "Enter Password"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                    }

                    Text {
                        text: dialog.ssid
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        color: M3Theme.m3OnSurfaceVariant
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }

            // Password field
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 46
                radius: 10
                color: M3Theme.m3SurfaceContainerHighest
                border.width: passwordInput.activeFocus ? 2 : 1
                border.color: passwordInput.activeFocus ? M3Theme.m3Primary : M3Theme.m3OutlineVariant

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 6
                    spacing: 8

                    Text {
                        text: "lock"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 18
                        color: passwordInput.activeFocus ? M3Theme.m3Primary : M3Theme.m3OnSurfaceVariant
                    }

                    TextInput {
                        id: passwordInput
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        color: M3Theme.m3OnSurface
                        echoMode: showPassword ? TextInput.Normal : TextInput.Password
                        passwordCharacter: "●"
                        selectByMouse: true
                        clip: true
                        focus: true

                        property bool showPassword: false

                        Keys.onEscapePressed: dialog.close()
                        Keys.onReturnPressed: {
                            if (text.length >= 8) {
                                dialog.submitted(text);
                                dialog.close();
                            }
                        }

                        Text {
                            visible: parent.text.length === 0
                            text: "Password"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            color: M3Theme.m3OnSurfaceVariant
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    // Show/hide toggle
                    Rectangle {
                        width: 32
                        height: 32
                        radius: 16
                        color: showPassMA.containsMouse ? Qt.alpha(M3Theme.m3OnSurface, 0.08) : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: passwordInput.showPassword ? "visibility" : "visibility_off"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        MouseArea {
                            id: showPassMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: passwordInput.showPassword = !passwordInput.showPassword
                        }
                    }
                }
            }

            // Error text
            Text {
                visible: passwordInput.text.length > 0 && passwordInput.text.length < 8
                text: "Minimum 8 characters"
                font.family: M3Theme.fontFamily
                font.pixelSize: 11
                color: M3Theme.m3Error
                Layout.leftMargin: 4
            }

            // Buttons
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 8

                Item {
                    Layout.fillWidth: true
                }

                // Cancel
                Rectangle {
                    width: 72
                    height: 36
                    radius: 18
                    color: cancelMA.containsMouse ? Qt.alpha(M3Theme.m3Primary, 0.08) : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "Cancel"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: M3Theme.m3Primary
                    }

                    MouseArea {
                        id: cancelMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: dialog.close()
                    }
                }

                // Connect
                Rectangle {
                    id: connectBtn
                    width: 88
                    height: 36
                    radius: 18

                    property bool canConnect: passwordInput.text.length >= 8

                    color: canConnect ? (connectMA.containsMouse ? Qt.lighter(M3Theme.m3Primary, 1.1) : M3Theme.m3Primary) : Qt.alpha(M3Theme.m3OnSurface, 0.12)

                    Text {
                        anchors.centerIn: parent
                        text: "Connect"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: connectBtn.canConnect ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: connectMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: connectBtn.canConnect ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: {
                            if (connectBtn.canConnect) {
                                dialog.submitted(passwordInput.text);
                                dialog.close();
                            }
                        }
                    }
                }
            }
        }
    }
}
