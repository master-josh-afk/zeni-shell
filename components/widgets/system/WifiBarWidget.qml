import QtQuick
import "../../theme"
import "../../../service" as Service

Rectangle {
    id: wifiWidget

    property bool isOpen: false
    signal clicked

    width: 32
    height: 32
    radius: 16
    color: {
        if (isOpen)
            return M3Theme.m3SecondaryContainer;
        if (wifiMA.containsMouse)
            return M3Theme.m3SurfaceContainerHighest;
        if (Service.SettingsService.showWidgetBackground)
            return M3Theme.m3SurfaceContainerHigh;
        return "transparent";
    }
    border.width: Service.SettingsService.showWidgetBackground ? 1 : 0
    border.color: Service.SettingsService.showWidgetBackground ? M3Theme.m3OutlineVariant : "transparent"
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined

    Behavior on color {
        ColorAnimation {
            duration: M3Theme.animFast
        }
    }

    Text {
        id: wifiIcon
        anchors.centerIn: parent
        text: Service.WiFiService.barIcon
        font.family: "Material Symbols Outlined"
        font.pixelSize: 20
        color: wifiWidget.isOpen ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant

        Behavior on color {
            ColorAnimation {
                duration: M3Theme.animFast
            }
        }
    }

    // Hover tooltip
    Rectangle {
        id: tooltip
        visible: wifiMA.containsMouse && !wifiWidget.isOpen
        opacity: visible ? 1 : 0

        // Position above the widget
        anchors.bottom: parent.top
        anchors.bottomMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter

        width: tooltipText.implicitWidth + 16
        height: tooltipText.implicitHeight + 8
        radius: 8
        color: M3Theme.m3SurfaceContainerHighest
        border.width: 1
        border.color: M3Theme.m3OutlineVariant

        // Show with delay
        Timer {
            id: tooltipDelay
            interval: 500
            running: wifiMA.containsMouse && !wifiWidget.isOpen
            onTriggered: tooltip.visible = true
        }

        onVisibleChanged: {
            if (!wifiMA.containsMouse)
                visible = false;
        }

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animFast
            }
        }

        Text {
            id: tooltipText
            anchors.centerIn: parent
            text: {
                if (!Service.WiFiService.wifiEnabled)
                    return "WiFi disabled";
                if (Service.WiFiService.connecting && Service.WiFiService.connectingTo !== "")
                    return "Connecting to " + Service.WiFiService.connectingTo + "...";
                // Use sticky _confirmedSSID to prevent flickering
                const ssid = Service.WiFiService._confirmedSSID || Service.WiFiService.activeConnection;
                if (ssid !== "")
                    return ssid;
                return "WiFi - Not connected";
            }
            font.family: M3Theme.fontFamily
            font.pixelSize: 12
            color: M3Theme.m3OnSurface
        }
    }

    MouseArea {
        id: wifiMA
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: wifiWidget.clicked()

        onContainsMouseChanged: {
            if (!containsMouse) {
                tooltip.visible = false;
                tooltipDelay.stop();
            }
        }
    }
}
