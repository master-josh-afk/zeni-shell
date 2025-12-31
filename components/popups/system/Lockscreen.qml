import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Mpris

import "."
import "../../theme"
import "../../../service" as Service

// Lock Screen using Wayland Session Lock
Scope {
    id: lockscreen

    property bool active: false
    property string password: ""
    property bool isAuthenticating: false
    property bool authFailed: false
    property string errorMessage: ""
    property string userName: ""
    property bool passwordVisible: false
    property bool triggerShake: false

    signal unlockRequested

    Component.onCompleted: {
        getUserInfo.running = true;
    }

    Timer {
        id: unloadTimer
        interval: 300
        onTriggered: lockscreen.active = false
    }

    function lock() {
        password = "";
        authFailed = false;
        errorMessage = "";
        isAuthenticating = false;
        passwordVisible = false;
        active = true;
    }

    function unlock() {
        unlockRequested();
        unloadTimer.start();
    }

    function authenticate() {
        if (password.length === 0 || isAuthenticating) return;
        
        isAuthenticating = true;
        authFailed = false;
        errorMessage = "";
        
        // Use su command to validate password
        const escapedPass = password.replace(/\\/g, '\\\\').replace(/'/g, "'\\''");
        authProcess.command = ["sh", "-c", "echo '" + escapedPass + "' | su -c 'echo SUCCESS' " + userName + " 2>/dev/null || echo FAIL"];
        authProcess.running = true;
    }

    Process {
        id: getUserInfo
        command: ["whoami"]
        stdout: SplitParser {
            onRead: data => { lockscreen.userName = data.trim(); }
        }
    }

    Process {
        id: authProcess
        property bool gotResult: false
        
        stdout: SplitParser {
            onRead: data => {
                const result = data.trim();
                if (result === "SUCCESS") {
                    authProcess.gotResult = true;
                    lockscreen.unlock();
                } else if (result === "FAIL" || result.includes("FAIL")) {
                    authProcess.gotResult = true;
                    lockscreen.authFailed = true;
                    lockscreen.errorMessage = "Incorrect password";
                    lockscreen.isAuthenticating = false;
                    lockscreen.password = "";
                    lockscreen.triggerShake = true;
                }
            }
        }
        
        onRunningChanged: {
            if (!running) gotResult = false;
        }
        
        onExited: function(exitCode, exitStatus) {
            if (lockscreen.isAuthenticating && !gotResult) {
                lockscreen.authFailed = true;
                lockscreen.errorMessage = "Authentication error";
                lockscreen.isAuthenticating = false;
                lockscreen.password = "";
                lockscreen.triggerShake = true;
            }
        }
    }

    // Wayland Session Lock
    WlSessionLock {
        id: sessionLock
        locked: lockscreen.active

        WlSessionLockSurface {
            id: lockSurface

            // Background
            Item {
                anchors.fill: parent

                Rectangle {
                    anchors.fill: parent
                    color: "#0a0a12"
                }

                Image {
                    id: wallpaperImage
                    anchors.fill: parent
                    source: Service.WallpaperService.wallpaperPath ? "file://" + Service.WallpaperService.wallpaperPath : ""
                    fillMode: Image.PreserveAspectCrop
                    visible: false
                    cache: true
                }

                MultiEffect {
                    source: wallpaperImage
                    anchors.fill: wallpaperImage
                    blurEnabled: true
                    blurMax: 100
                    blur: 0.8
                    brightness: -0.15
                    saturation: 0.4
                    visible: wallpaperImage.status === Image.Ready
                }

                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.5) }
                        GradientStop { position: 0.5; color: Qt.rgba(0, 0, 0, 0.3) }
                        GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.6) }
                    }
                }
            }

            // Main Content
            Item {
                anchors.fill: parent

                // TOP LEFT - Session Controls
                Row {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.topMargin: 40
                    anchors.leftMargin: 40
                    spacing: 10

                    SessionButton {
                        icon: "dark_mode"
                        onClicked: suspendProc.running = true
                    }
                    SessionButton {
                        icon: "restart_alt"
                        onClicked: rebootProc.running = true
                    }
                    SessionButton {
                        icon: "power_settings_new"
                        danger: true
                        onClicked: poweroffProc.running = true
                    }

                    Process { id: suspendProc; command: ["systemctl", "suspend"] }
                    Process { id: rebootProc; command: ["systemctl", "reboot"] }
                    Process { id: poweroffProc; command: ["systemctl", "poweroff"] }
                }

                // TOP RIGHT - Status
                Rectangle {
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.topMargin: 40
                    anchors.rightMargin: 40
                    width: statusRow.width + 24
                    height: 44
                    radius: 22
                    color: Qt.rgba(255, 255, 255, 0.08)
                    border.color: Qt.rgba(255, 255, 255, 0.12)
                    border.width: 1

                    Row {
                        id: statusRow
                        anchors.centerIn: parent
                        spacing: 16

                        Row {
                            spacing: 6
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                text: Service.WiFiService.wifiEnabled ? "wifi" : "wifi_off"
                                font.family: M3Theme.iconFont
                                font.pixelSize: 16
                                color: Qt.rgba(1, 1, 1, 0.7)
                            }
                        }

                        Row {
                            spacing: 6
                            anchors.verticalCenter: parent.verticalCenter
                            visible: Service.BatteryService.percentage > 0
                            Text {
                                text: Service.BatteryService.charging ? "battery_charging_full" : 
                                      Service.BatteryService.percentage > 80 ? "battery_full" :
                                      Service.BatteryService.percentage > 20 ? "battery_3_bar" : "battery_1_bar"
                                font.family: M3Theme.iconFont
                                font.pixelSize: 16
                                color: Service.BatteryService.percentage <= 20 ? "#ff6b6b" : Qt.rgba(1, 1, 1, 0.7)
                            }
                            Text {
                                text: Service.BatteryService.percentage + "%"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 12
                                color: Qt.rgba(1, 1, 1, 0.7)
                            }
                        }
                    }
                }


                // CENTER - Time & Password
                Item {
                    anchors.centerIn: parent
                    width: parent.width
                    height: centerColumn.height

                    ColumnLayout {
                        id: centerColumn
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 0

                        // Time - macOS style frosted white
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: Service.TimeService.timeShort
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 180
                            font.weight: Font.Bold
                            font.letterSpacing: -6
                            color: Qt.rgba(1, 1, 1, 0.85)
                            
                            layer.enabled: true
                            layer.effect: MultiEffect {
                                blurEnabled: true
                                blurMax: 4
                                blur: 0.08
                                shadowEnabled: true
                                shadowColor: Qt.rgba(1, 1, 1, 0.15)
                                shadowBlur: 0.6
                                shadowScale: 1.01
                            }
                        }

                        // Date
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.topMargin: -8
                            text: Service.TimeService.date
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 22
                            font.weight: Font.Medium
                            color: Qt.rgba(1, 1, 1, 0.6)
                        }

                        Item { Layout.preferredHeight: 120 }

                        // User Card
                        Rectangle {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: userRow.width + 32
                            Layout.preferredHeight: 56
                            radius: 28
                            color: Qt.rgba(255, 255, 255, 0.08)
                            border.color: Qt.rgba(255, 255, 255, 0.12)
                            border.width: 1

                            Row {
                                id: userRow
                                anchors.centerIn: parent
                                spacing: 12

                                Rectangle {
                                    width: 36
                                    height: 36
                                    radius: 18
                                    color: M3Theme.m3Primary
                                    anchors.verticalCenter: parent.verticalCenter
                                    Text {
                                        anchors.centerIn: parent
                                        text: lockscreen.userName.length > 0 ? lockscreen.userName[0].toUpperCase() : "U"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 16
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnPrimary
                                    }
                                }

                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    Text {
                                        text: "Welcome back"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 11
                                        color: Qt.rgba(1, 1, 1, 0.5)
                                    }
                                    Text {
                                        text: lockscreen.userName
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 14
                                        font.weight: Font.Medium
                                        color: Qt.rgba(1, 1, 1, 0.9)
                                    }
                                }
                            }
                        }

                        Item { Layout.preferredHeight: 32 }

                        // Password Input
                        Item {
                            id: passwordContainer
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: 280
                            Layout.preferredHeight: 48
                            property real baseX: 0
                            Component.onCompleted: baseX = x

                            Rectangle {
                                anchors.fill: parent
                                radius: 24
                                color: Qt.rgba(255, 255, 255, 0.1)
                                border.color: lockscreen.authFailed ? "#ff6b6b" : 
                                              passwordField.activeFocus ? M3Theme.m3Primary : Qt.rgba(255, 255, 255, 0.2)
                                border.width: passwordField.activeFocus || lockscreen.authFailed ? 2 : 1

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 16
                                    anchors.rightMargin: 10
                                    spacing: 8

                                    Text {
                                        text: lockscreen.isAuthenticating ? "sync" : (lockscreen.authFailed ? "error" : "lock")
                                        font.family: M3Theme.iconFont
                                        font.pixelSize: 20
                                        color: lockscreen.authFailed ? "#ff6b6b" : Qt.rgba(1, 1, 1, 0.5)
                                        RotationAnimation on rotation {
                                            running: lockscreen.isAuthenticating
                                            from: 0; to: 360; duration: 1000; loops: Animation.Infinite
                                        }
                                    }

                                    TextInput {
                                        id: passwordField
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        verticalAlignment: TextInput.AlignVCenter
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 14
                                        color: "#FFFFFF"
                                        echoMode: lockscreen.passwordVisible ? TextInput.Normal : TextInput.Password
                                        passwordCharacter: "●"
                                        clip: true
                                        enabled: !lockscreen.isAuthenticating
                                        text: lockscreen.password
                                        focus: true

                                        onTextChanged: {
                                            lockscreen.password = text;
                                            lockscreen.authFailed = false;
                                        }

                                        Keys.onPressed: event => {
                                            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                                lockscreen.authenticate();
                                                event.accepted = true;
                                            }
                                        }

                                        Text {
                                            anchors.fill: parent
                                            verticalAlignment: Text.AlignVCenter
                                            text: lockscreen.isAuthenticating ? "Verifying..." : "Enter password"
                                            font.family: M3Theme.fontFamily
                                            font.pixelSize: 14
                                            color: Qt.rgba(1, 1, 1, 0.35)
                                            visible: passwordField.text === "" && !passwordField.activeFocus
                                        }

                                        Component.onCompleted: forceActiveFocus()
                                    }

                                    // Eye button
                                    Rectangle {
                                        width: 32; height: 32; radius: 16
                                        color: eyeMA.containsMouse ? Qt.rgba(255, 255, 255, 0.15) : "transparent"
                                        visible: lockscreen.password.length > 0 && !lockscreen.isAuthenticating
                                        Text {
                                            anchors.centerIn: parent
                                            text: lockscreen.passwordVisible ? "visibility_off" : "visibility"
                                            font.family: M3Theme.iconFont
                                            font.pixelSize: 18
                                            color: Qt.rgba(1, 1, 1, 0.6)
                                        }
                                        MouseArea {
                                            id: eyeMA
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: lockscreen.passwordVisible = !lockscreen.passwordVisible
                                        }
                                    }

                                    // Submit button
                                    Rectangle {
                                        width: 32; height: 32; radius: 16
                                        color: submitMA.containsMouse ? M3Theme.m3Primary : Qt.rgba(255, 255, 255, 0.15)
                                        visible: lockscreen.password.length > 0 && !lockscreen.isAuthenticating
                                        Text {
                                            anchors.centerIn: parent
                                            text: "arrow_forward"
                                            font.family: M3Theme.iconFont
                                            font.pixelSize: 18
                                            color: submitMA.containsMouse ? M3Theme.m3OnPrimary : "#FFFFFF"
                                        }
                                        MouseArea {
                                            id: submitMA
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: lockscreen.authenticate()
                                        }
                                    }
                                }
                            }

                            SequentialAnimation {
                                id: shakeAnimation
                                loops: 1
                                NumberAnimation { target: passwordContainer; property: "x"; to: passwordContainer.baseX + 15; duration: 40 }
                                NumberAnimation { target: passwordContainer; property: "x"; to: passwordContainer.baseX - 15; duration: 40 }
                                NumberAnimation { target: passwordContainer; property: "x"; to: passwordContainer.baseX + 10; duration: 40 }
                                NumberAnimation { target: passwordContainer; property: "x"; to: passwordContainer.baseX - 10; duration: 40 }
                                NumberAnimation { target: passwordContainer; property: "x"; to: passwordContainer.baseX; duration: 40 }
                                onFinished: lockscreen.triggerShake = false
                            }

                            Connections {
                                target: lockscreen
                                function onTriggerShakeChanged() {
                                    if (lockscreen.triggerShake) {
                                        shakeAnimation.start();
                                        passwordField.forceActiveFocus();
                                    }
                                }
                            }
                        }

                        // Error message
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.topMargin: 10
                            text: lockscreen.errorMessage || "Incorrect password"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            color: "#ff6b6b"
                            opacity: lockscreen.authFailed ? 1 : 0
                        }
                    }
                }

                // Hint
                Text {
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 30
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Press Enter to unlock"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 11
                    color: Qt.rgba(1, 1, 1, 0.25)
                }
            }
        }
    }

    // Session Button Component
    component SessionButton: Rectangle {
        property string icon: ""
        property bool danger: false
        signal clicked()

        width: 40; height: 40; radius: 20
        color: ma.containsMouse ? (danger ? Qt.rgba(255, 100, 100, 0.2) : Qt.rgba(255, 255, 255, 0.12)) : Qt.rgba(255, 255, 255, 0.06)
        border.color: Qt.rgba(255, 255, 255, 0.1)
        border.width: 1

        Text {
            anchors.centerIn: parent
            text: parent.icon
            font.family: M3Theme.iconFont
            font.pixelSize: 18
            color: ma.containsMouse && parent.danger ? "#ff6b6b" : Qt.rgba(1, 1, 1, 0.6)
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }
}
