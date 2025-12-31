import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

import "../../theme"
import "../../../service" as Service

PanelWindow {
    id: root

    required property var screen

    property int maxNotifications: 4
    property int cardWidth: 400

    anchors {
        top: true
        right: true
    }

    margins {
        top: Service.SettingsService.barPosition === "top" ? Service.SettingsService.barHeight + 16 : 16
        right: 16
    }

    implicitWidth: cardWidth + 32
    implicitHeight: Math.max(1, notificationStack.implicitHeight + 16)

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:notifications"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    mask: Region { item: notificationStack }

    visible: true
    color: "transparent"

    property var notificationObjects: ({})

    ListModel {
        id: notificationModel
    }

    Connections {
        target: Service.NotificationService

        function onNotificationReceived(notification) {
            notification.tracked = true;
            
            var actionsJson = JSON.stringify((notification.actions || []).map(function(a) {
                return {
                    text: a.text || "Action",
                    identifier: a.identifier || ""
                };
            }));
            
            root.notificationObjects[notification.id] = {
                notification: notification
            };

            notificationModel.insert(0, {
                notifId: notification.id,
                summary: notification.summary || "Notification",
                body: notification.body || "",
                appIcon: notification.appIcon || "",
                appName: getAppName(notification.appName || notification.desktopEntry || ""),
                urgency: notification.urgency,
                expireTimeout: notification.expireTimeout > 0 ? notification.expireTimeout * 1000 : 5000,
                actionsJson: actionsJson,
                timestamp: Date.now()
            });

            while (notificationModel.count > root.maxNotifications) {
                var oldId = notificationModel.get(notificationModel.count - 1).notifId;
                var oldNotif = root.notificationObjects[oldId];
                if (oldNotif && oldNotif.notification) {
                    oldNotif.notification.dismiss();
                }
                delete root.notificationObjects[oldId];
                notificationModel.remove(notificationModel.count - 1);
            }
        }
    }

    function getAppName(name) {
        if (!name || name.trim() === "") return "";
        name = name.trim();
        
        if (name.includes(".") && (name.startsWith("com.") || name.startsWith("org.") || name.startsWith("io.") || name.startsWith("net."))) {
            var parts = name.split(".");
            var appPart = parts[parts.length - 1];
            if (!appPart || appPart === "app" || appPart === "desktop") {
                appPart = parts[parts.length - 2] || parts[0];
            }
            if (appPart) name = appPart;
        }
        
        return name.charAt(0).toUpperCase() + name.slice(1);
    }

    function formatTime(timestamp) {
        var diff = Date.now() - timestamp;
        if (diff < 60000) return "now";
        if (diff < 3600000) return Math.floor(diff / 60000) + "m ago";
        if (diff < 86400000) return Math.floor(diff / 3600000) + "h ago";
        return Math.floor(diff / 86400000) + "d ago";
    }

    function invokeAction(notifId, actionIdentifier) {
        var notifData = root.notificationObjects[notifId];
        if (!notifData || !notifData.notification || !notifData.notification.actions) return false;
        
        for (var i = 0; i < notifData.notification.actions.length; i++) {
            var action = notifData.notification.actions[i];
            if (action.identifier === actionIdentifier && action.invoke) {
                action.invoke();
                return true;
            }
        }
        return false;
    }

    function dismissNotification(notifId, immediate) {
        if (immediate) {
            for (var i = 0; i < notificationModel.count; i++) {
                if (notificationModel.get(i).notifId === notifId) {
                    notificationModel.remove(i);
                    break;
                }
            }
            var notif = root.notificationObjects[notifId];
            if (notif && notif.dismiss) notif.dismiss();
            delete root.notificationObjects[notifId];
        } else {
            for (var j = 0; j < listView.count; j++) {
                var item = listView.itemAtIndex(j);
                if (item && item.currentNotifId === notifId && !item.isDismissing) {
                    item.startExitAnimation();
                    return;
                }
            }
            dismissNotification(notifId, true);
        }
    }

    // Main notification stack
    ColumnLayout {
        id: notificationStack
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 8
        spacing: 12
        width: root.cardWidth

        Behavior on implicitHeight {
            NumberAnimation {
                duration: M3Theme.animMedium
                easing.type: Easing.OutCubic
            }
        }

        ListView {
            id: listView
            Layout.fillWidth: true
            Layout.preferredHeight: contentHeight
            spacing: 12
            model: notificationModel
            interactive: false

            displaced: Transition {
                NumberAnimation { 
                    properties: "y"
                    duration: M3Theme.animMedium
                    easing.type: Easing.OutCubic 
                }
            }

            delegate: Item {
                id: delegateRoot
                width: listView.width
                height: card.height
                x: 0

                property int currentNotifId: model.notifId
                property real progress: 1.0
                property bool isDismissing: false
                property bool isHovered: cardMouse.containsMouse

                function startExitAnimation() {
                    if (isDismissing) return;
                    isDismissing = true;
                    dismissTimer.stop();
                    progressAnim.stop();
                    exitAnim.start();
                }

                Timer {
                    id: dismissTimer
                    interval: model.expireTimeout
                    running: !delegateRoot.isHovered && !delegateRoot.isDismissing
                    onTriggered: delegateRoot.startExitAnimation()
                }

                NumberAnimation on progress {
                    id: progressAnim
                    running: dismissTimer.running
                    from: 1.0; to: 0.0
                    duration: dismissTimer.interval
                }

                Connections {
                    target: cardMouse
                    function onContainsMouseChanged() {
                        if (cardMouse.containsMouse) {
                            progressAnim.stop();
                            delegateRoot.progress = 1.0;
                        } else {
                            progressAnim.from = 1.0;
                            progressAnim.duration = dismissTimer.interval;
                            progressAnim.restart();
                        }
                    }
                }

                // Card with glassmorphism effect
                Rectangle {
                    id: card
                    width: root.cardWidth
                    height: contentColumn.implicitHeight + 28
                    radius: 24
                    color: Qt.rgba(M3Theme.m3SurfaceContainer.r, M3Theme.m3SurfaceContainer.g, M3Theme.m3SurfaceContainer.b, 0.95)
                    x: delegateRoot.x

                    // Subtle gradient overlay
                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        gradient: Gradient {
                            GradientStop { 
                                position: 0.0
                                color: Qt.rgba(1, 1, 1, 0.05)
                            }
                            GradientStop { 
                                position: 1.0
                                color: "transparent"
                            }
                        }
                    }

                    // Border
                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: "transparent"
                        border.width: 1
                        border.color: model.urgency === NotificationUrgency.Critical 
                            ? Qt.rgba(M3Theme.m3Error.r, M3Theme.m3Error.g, M3Theme.m3Error.b, 0.6)
                            : Qt.rgba(M3Theme.m3OutlineVariant.r, M3Theme.m3OutlineVariant.g, M3Theme.m3OutlineVariant.b, 0.4)
                    }

                    // Swipe to dismiss
                    MouseArea {
                        id: cardMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        property real startX: 0

                        onPressed: function(mouse) { startX = mouse.x }
                        onPositionChanged: function(mouse) {
                            if (pressed && mouse.x - startX > 0) 
                                delegateRoot.x = mouse.x - startX
                        }
                        onReleased: {
                            if (delegateRoot.x > root.cardWidth * 0.25) 
                                delegateRoot.startExitAnimation()
                            else 
                                delegateRoot.x = 0
                        }
                        onCanceled: delegateRoot.x = 0
                    }

                    Behavior on x {
                        enabled: !cardMouse.pressed
                        NumberAnimation { 
                            duration: M3Theme.animNormal
                            easing.type: Easing.OutCubic 
                        }
                    }

                    ColumnLayout {
                        id: contentColumn
                        anchors.fill: parent
                        anchors.margins: 14
                        anchors.topMargin: 16
                        spacing: 10

                        // Header row
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            // App icon with colored background
                            Rectangle {
                                id: iconContainer
                                width: 44
                                height: 44
                                radius: 14
                                color: model.urgency === NotificationUrgency.Critical 
                                    ? M3Theme.m3ErrorContainer 
                                    : M3Theme.m3PrimaryContainer

                                // Helper to determine icon source
                                property bool isFilePath: model.appIcon && (model.appIcon.startsWith("/") || model.appIcon.startsWith("file://"))
                                property string iconSource: {
                                    if (!model.appIcon) return "";
                                    if (isFilePath) {
                                        return model.appIcon.startsWith("file://") ? model.appIcon : ("file://" + model.appIcon);
                                    }
                                    return "image://icon/" + model.appIcon;
                                }

                                Image {
                                    id: appIcon
                                    anchors.centerIn: parent
                                    width: 26
                                    height: 26
                                    source: iconContainer.iconSource
                                    sourceSize: Qt.size(26, 26)
                                    visible: status === Image.Ready
                                    fillMode: Image.PreserveAspectFit
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: model.urgency === NotificationUrgency.Critical ? "priority_high" : "notifications"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 24
                                    color: model.urgency === NotificationUrgency.Critical 
                                        ? M3Theme.m3OnErrorContainer 
                                        : M3Theme.m3OnPrimaryContainer
                                    visible: !appIcon.visible
                                }
                            }

                            // Title and app info
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 3

                                Text {
                                    Layout.fillWidth: true
                                    text: model.summary
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 15
                                    font.weight: Font.DemiBold
                                    color: M3Theme.m3OnSurface
                                    wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6
                                    visible: model.appName !== ""

                                    // Urgency dot
                                    Rectangle {
                                        width: 6
                                        height: 6
                                        radius: 3
                                        color: model.urgency === NotificationUrgency.Critical 
                                            ? M3Theme.m3Error 
                                            : model.urgency === NotificationUrgency.Low 
                                                ? M3Theme.m3OnSurfaceVariant 
                                                : M3Theme.m3Primary
                                    }

                                    Text {
                                        text: model.appName
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 12
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnSurfaceVariant
                                    }

                                    Text {
                                        text: "•"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 12
                                        color: M3Theme.m3OnSurfaceVariant
                                        opacity: 0.5
                                    }

                                    Text {
                                        text: root.formatTime(model.timestamp)
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 11
                                        color: M3Theme.m3OnSurfaceVariant
                                        opacity: 0.7
                                    }
                                }
                            }

                            // Close button
                            Rectangle {
                                width: 32
                                height: 32
                                radius: 16
                                color: closeBtn.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
                                opacity: delegateRoot.isHovered ? 1 : 0

                                Behavior on opacity { 
                                    NumberAnimation { duration: M3Theme.animFast } 
                                }
                                Behavior on color { 
                                    ColorAnimation { duration: M3Theme.animFast } 
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: "close"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 18
                                    color: M3Theme.m3OnSurfaceVariant
                                }

                                MouseArea {
                                    id: closeBtn
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: delegateRoot.startExitAnimation()
                                }
                            }
                        }

                        // Body text
                        Text {
                            Layout.fillWidth: true
                            Layout.leftMargin: 2
                            text: model.body
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 13
                            color: M3Theme.m3OnSurfaceVariant
                            wrapMode: Text.Wrap
                            maximumLineCount: 4
                            elide: Text.ElideRight
                            visible: model.body !== ""
                            lineHeight: 1.35
                        }

                        // Action buttons
                        Flow {
                            id: actionsFlow
                            Layout.fillWidth: true
                            Layout.topMargin: 4
                            spacing: 8

                            property int parentNotifId: delegateRoot.currentNotifId
                            property var parsedActions: {
                                try {
                                    return model.actionsJson ? JSON.parse(model.actionsJson) : [];
                                } catch (e) {
                                    return [];
                                }
                            }
                            visible: parsedActions.length > 0

                            Repeater {
                                model: actionsFlow.parsedActions

                                Rectangle {
                                    width: Math.min(actionText.implicitWidth + 28, root.cardWidth / 2 - 16)
                                    height: 34
                                    radius: 17
                                    color: actMA.containsMouse 
                                        ? M3Theme.m3Primary 
                                        : M3Theme.m3SecondaryContainer

                                    Behavior on color { 
                                        ColorAnimation { duration: M3Theme.animFast } 
                                    }

                                    property var actionData: modelData

                                    Text {
                                        id: actionText
                                        anchors.centerIn: parent
                                        width: parent.width - 20
                                        horizontalAlignment: Text.AlignHCenter
                                        text: parent.actionData ? parent.actionData.text : ""
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 13
                                        font.weight: Font.Medium
                                        color: actMA.containsMouse 
                                            ? M3Theme.m3OnPrimary 
                                            : M3Theme.m3OnSecondaryContainer
                                        elide: Text.ElideRight
                                    }

                                    MouseArea {
                                        id: actMA
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (parent.actionData) {
                                                root.invokeAction(actionsFlow.parentNotifId, parent.actionData.identifier);
                                                delegateRoot.startExitAnimation();
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Shadow
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowColor: Qt.rgba(0, 0, 0, 0.25)
                        shadowBlur: 0.6
                        shadowVerticalOffset: 4
                        shadowHorizontalOffset: 0
                    }
                }

                // Entry animation
                Component.onCompleted: entryAnim.start()

                ParallelAnimation {
                    id: entryAnim
                    NumberAnimation { 
                        target: delegateRoot
                        property: "opacity"
                        from: 0
                        to: 1
                        duration: M3Theme.animMedium
                        easing.type: Easing.OutCubic
                    }
                    NumberAnimation { 
                        target: delegateRoot
                        property: "x"
                        from: root.cardWidth + 20
                        to: 0
                        duration: M3Theme.animSlow
                        easing.type: Easing.OutBack
                        easing.overshoot: 0.8
                    }
                    NumberAnimation { 
                        target: delegateRoot
                        property: "scale"
                        from: 0.85
                        to: 1
                        duration: M3Theme.animMedium
                        easing.type: Easing.OutBack
                    }
                }

                // Exit animation
                ParallelAnimation {
                    id: exitAnim
                    NumberAnimation { 
                        target: delegateRoot
                        property: "opacity"
                        to: 0
                        duration: M3Theme.animNormal
                        easing.type: Easing.InCubic 
                    }
                    NumberAnimation { 
                        target: delegateRoot
                        property: "x"
                        to: root.cardWidth + 30
                        duration: M3Theme.animNormal
                        easing.type: Easing.InCubic 
                    }
                    NumberAnimation { 
                        target: delegateRoot
                        property: "scale"
                        to: 0.9
                        duration: M3Theme.animNormal
                        easing.type: Easing.InCubic 
                    }
                    onFinished: root.dismissNotification(delegateRoot.currentNotifId, true)
                }
            }
        }
    }
}
