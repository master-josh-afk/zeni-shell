import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../theme"
import "../../../service" as Service

Rectangle {
    id: activeWindowWidget

    property int maxWidth: 160
    
    implicitWidth: visible ? Math.min(contentRow.implicitWidth + 20, maxWidth + 20) : 0
    implicitHeight: 32
    visible: Service.CompositorService.hasActiveWindow
    
    radius: 16
    color: mouseArea.containsMouse ? M3Theme.m3SurfaceContainerHighest : (Service.SettingsService.showWidgetBackground ? M3Theme.m3SurfaceContainerHigh : "transparent")
    border.width: Service.SettingsService.showWidgetBackground ? 1 : 0
    border.color: Service.SettingsService.showWidgetBackground ? M3Theme.m3OutlineVariant : "transparent"

    // Full title for scrolling
    readonly property string fullTitle: {
        const appId = Service.CompositorService.activeWindowAppId;
        const title = Service.CompositorService.activeWindowTitle;
        if (!appId) return "";
        const appName = Service.CompositorService.formatAppName(appId);
        if (title && title !== appName && title.length > 0) {
            return appName + " — " + title;
        }
        return appName;
    }

    // Check if text needs scrolling
    readonly property bool needsScrolling: fullTextMetrics.width > titleContainer.width

    // Hidden text to measure full width
    Text {
        id: fullTextMetrics
        visible: false
        text: fullTitle
        font.family: M3Theme.fontFamily
        font.pixelSize: 12
    }

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: 8

        Image {
            id: appIcon
            width: 18
            height: 18
            anchors.verticalCenter: parent.verticalCenter
            source: Service.CompositorService.activeWindowAppId ? Quickshell.iconPath(Service.CompositorService.activeWindowAppId, true) : ""
            sourceSize.width: 18
            sourceSize.height: 18
            visible: status === Image.Ready
            cache: true
        }

        // Title container with clipping for scroll effect
        Item {
            id: titleContainer
            width: Math.min(fullTextMetrics.width, maxWidth - (appIcon.visible ? appIcon.width + contentRow.spacing : 0))
            height: 20
            anchors.verticalCenter: parent.verticalCenter
            clip: true

            // Scrolling text container
            Item {
                id: scrollContainer
                height: parent.height
                width: scrollRow.implicitWidth

                property real scrollX: 0
                x: scrollX

                Row {
                    id: scrollRow
                    spacing: 40

                    Text {
                        id: titleText
                        text: fullTitle
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurface
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    // Second copy for seamless scrolling
                    Text {
                        text: fullTitle
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurface
                        anchors.verticalCenter: parent.verticalCenter
                        visible: needsScrolling && mouseArea.containsMouse
                    }
                }

                // Reset animation when mouse leaves
                NumberAnimation on scrollX {
                    id: resetAnimation
                    running: !mouseArea.containsMouse && scrollContainer.scrollX !== 0
                    to: 0
                    duration: 300
                    easing.type: Easing.OutCubic
                }

                // Scroll animation on hover
                NumberAnimation on scrollX {
                    id: scrollAnimation
                    running: mouseArea.containsMouse && needsScrolling
                    from: 0
                    to: -(fullTextMetrics.width + 40)
                    duration: Math.max(3000, fullTitle.length * 80)
                    loops: Animation.Infinite
                    easing.type: Easing.Linear
                }
            }
        }
    }

    // Mouse area for hover detection
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.NoButton
    }
    
    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }
}
