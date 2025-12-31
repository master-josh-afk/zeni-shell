import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland

import "."
import "../../theme"
import "../../../service" as Service

PanelWindow {
    id: powerMenuWindow

    required property var screen
    property bool isOpen: false
    
    // Countdown state
    property bool countdownActive: false
    property int countdownSeconds: 5
    property string pendingAction: ""
    property string pendingActionLabel: ""

    // Lock the session
    function lock() {
        powerMenuWindow.isOpen = false;
        Quickshell.execDetached(["loginctl", "lock-session"]);
    }

    // Suspend the system
    function suspend() {
        powerMenuWindow.isOpen = false;
        // Optionally lock before suspend
        if (Service.SettingsService.lockOnSuspend) {
            Quickshell.execDetached(["loginctl", "lock-session"]);
        }
        Quickshell.execDetached(["systemctl", "suspend"]);
    }

    // Logout from compositor
    function logout() {
        powerMenuWindow.isOpen = false;
        Service.CompositorService.logout();
    }
    
    // Start countdown for an action
    function startCountdown(action, label) {
        pendingAction = action;
        pendingActionLabel = label;
        countdownSeconds = 5;
        countdownActive = true;
        countdownTimer.start();
    }
    
    // Cancel countdown
    function cancelCountdown() {
        countdownActive = false;
        countdownTimer.stop();
        pendingAction = "";
        pendingActionLabel = "";
        countdownSeconds = 5;
    }
    
    // Execute the pending action
    function executeAction() {
        countdownActive = false;
        countdownTimer.stop();
        powerMenuWindow.isOpen = false;
        
        if (pendingAction === "reboot") {
            Quickshell.execDetached(["sh", "-c", "systemctl reboot || loginctl reboot"]);
        } else if (pendingAction === "shutdown") {
            Quickshell.execDetached(["sh", "-c", "systemctl poweroff || loginctl poweroff"]);
        }
    }
    
    // Countdown timer
    Timer {
        id: countdownTimer
        interval: 1000
        repeat: true
        onTriggered: {
            countdownSeconds--;
            if (countdownSeconds <= 0) {
                executeAction();
            }
        }
    }
    
    // Reset countdown when menu closes
    onIsOpenChanged: {
        if (!isOpen) {
            cancelCountdown();
        }
    }

    // Make it cover the whole screen
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    // Layer shell configuration
    WlrLayershell.layer: WlrLayershell.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Shortcut {
        sequence: "Escape"
        onActivated: powerMenuWindow.isOpen = false
    }

    // Hide when not open
    visible: isOpen

    color: "transparent"

    // Dim background
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.6)
        opacity: powerMenuWindow.isOpen ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animMedium
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: powerMenuWindow.isOpen = false
        }
    }

    // Main Content Card
    Rectangle {
        id: menuCard
        anchors.centerIn: parent
        width: 370
        height: contentColumn.implicitHeight + 48
        radius: 28
        color: M3Theme.m3SurfaceContainer
        border.color: M3Theme.m3OutlineVariant
        border.width: 1

        // Animation
        scale: powerMenuWindow.isOpen ? 1 : 0.95
        opacity: powerMenuWindow.isOpen ? 1 : 0

        Behavior on scale {
            NumberAnimation {
                duration: M3Theme.animSlow
                easing.type: Easing.OutBack
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animMedium
            }
        }

        ColumnLayout {
            id: contentColumn
            anchors.centerIn: parent
            width: parent.width - 48
            spacing: 12

            // Header
            Text {
                text: "Power Menu"
                font.family: M3Theme.fontFamily
                font.pixelSize: 22
                font.weight: Font.Bold
                color: M3Theme.m3OnSurface
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: 12
            }

            // Lock
            Rectangle {
                Layout.fillWidth: true
                height: 56
                radius: 28
                color: lockMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh

                Behavior on color {
                    ColorAnimation {
                        duration: M3Theme.animNormal
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    spacing: 16

                    Text {
                        text: "lock"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: M3Theme.m3OnSurface
                    }

                    Text {
                        text: "Lock"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                        Layout.fillWidth: true
                    }
                }

                MouseArea {
                    id: lockMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: powerMenuWindow.lock()
                }
            }

            // Suspend
            Rectangle {
                Layout.fillWidth: true
                height: 56
                radius: 28
                color: suspendMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh

                Behavior on color {
                    ColorAnimation {
                        duration: M3Theme.animNormal
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    spacing: 16

                    Text {
                        text: "bedtime"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: M3Theme.m3OnSurface
                    }

                    Text {
                        text: "Suspend"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                        Layout.fillWidth: true
                    }
                }

                MouseArea {
                    id: suspendMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: powerMenuWindow.suspend()
                }
            }

            // Logout
            Rectangle {
                Layout.fillWidth: true
                height: 56
                radius: 28
                color: logoutMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh

                Behavior on color {
                    ColorAnimation {
                        duration: M3Theme.animNormal
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    spacing: 16

                    Text {
                        text: "logout"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: M3Theme.m3OnSurface
                    }

                    Text {
                        text: "Logout"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                        Layout.fillWidth: true
                    }
                }

                MouseArea {
                    id: logoutMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: powerMenuWindow.logout()
                }
            }

            // Reboot
            Rectangle {
                Layout.fillWidth: true
                height: 56
                radius: 28
                color: {
                    if (pendingAction === "reboot") return M3Theme.m3PrimaryContainer
                    if (rebootMA.containsMouse) return M3Theme.m3SurfaceContainerHighest
                    return M3Theme.m3SurfaceContainerHigh
                }

                Behavior on color {
                    ColorAnimation { duration: M3Theme.animNormal }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    spacing: 16

                    Text {
                        text: "restart_alt"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: pendingAction === "reboot" ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurface
                    }

                    Text {
                        text: pendingAction === "reboot" ? "Rebooting in " + countdownSeconds + "..." : "Reboot"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: pendingAction === "reboot" ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurface
                        Layout.fillWidth: true
                    }

                    // Cancel button (inline)
                    Text {
                        text: "close"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnPrimaryContainer
                        visible: pendingAction === "reboot"
                        
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -8
                            cursorShape: Qt.PointingHandCursor
                            onClicked: cancelCountdown()
                        }
                    }
                }

                MouseArea {
                    id: rebootMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (pendingAction === "reboot") {
                            cancelCountdown()
                        } else if (!countdownActive) {
                            startCountdown("reboot", "Rebooting")
                        }
                    }
                }
            }

            // Shutdown
            Rectangle {
                Layout.fillWidth: true
                height: 56
                radius: 28
                color: {
                    if (pendingAction === "shutdown") return M3Theme.m3ErrorContainer
                    if (shutdownMA.containsMouse) return M3Theme.m3ErrorContainer
                    return M3Theme.m3SurfaceContainerHigh
                }

                Behavior on color {
                    ColorAnimation { duration: M3Theme.animNormal }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    spacing: 16

                    Text {
                        text: "power_settings_new"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: (pendingAction === "shutdown" || shutdownMA.containsMouse) ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurface
                    }

                    Text {
                        text: pendingAction === "shutdown" ? "Shutting down in " + countdownSeconds + "..." : "Power Off"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: (pendingAction === "shutdown" || shutdownMA.containsMouse) ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurface
                        Layout.fillWidth: true
                    }

                    // Cancel button (inline)
                    Text {
                        text: "close"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnErrorContainer
                        visible: pendingAction === "shutdown"
                        
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -8
                            cursorShape: Qt.PointingHandCursor
                            onClicked: cancelCountdown()
                        }
                    }
                }

                MouseArea {
                    id: shutdownMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (pendingAction === "shutdown") {
                            cancelCountdown()
                        } else if (!countdownActive) {
                            startCountdown("shutdown", "Shutting down")
                        }
                    }
                }
            }
        }
    }
}
