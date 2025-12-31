import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "."
import "settings"
import "popups"
import "widgets"
import "theme"
import "../service" as Service
import Qt.labs.settings

PanelWindow {
    id: bar

    required property ShellScreen modelData
    screen: modelData

    // ========================================
    // Bar Configuration from Settings
    // ========================================
    property string barStyle: Service.SettingsService.barStyle
    property bool isIslands: barStyle === "islands"
    property bool isPill: barStyle === "pill"
    property bool isFull: barStyle === "full"

    property string barPosition: Service.SettingsService.barPosition
    property int barHeight: Service.SettingsService.barHeight
    property bool barFloating: Service.SettingsService.barFloating
    property int barMargin: Service.SettingsService.barMargin
    property real barOpacity: Service.SettingsService.barOpacity
    property bool barShowBorder: Service.SettingsService.barShowBorder
    property bool isEditMode: Service.SettingsService.barEditMode

    property int curveSize: 14

    // Expose screen recorder popup for widget access
    property alias screenRecorderPopup: screenRecorderPopup

    // WiFi password dialog
    property alias wifiPasswordDialog: wifiPasswordDialogLoader.item

    // ========================================
    // Panel Positioning (dynamic based on settings)
    // ========================================
    anchors {
        top: barPosition === "top"
        bottom: barPosition === "bottom"
        left: true
        right: true
    }

    implicitHeight: barHeight
    margins {
        top: barPosition === "top" ? ((barFloating || isIslands) ? barMargin : (isFull ? 0 : 6)) : 0
        bottom: barPosition === "bottom" ? ((barFloating || isIslands) ? barMargin : (isFull ? 0 : 6)) : 0
        left: (barFloating || isIslands) ? barMargin : (isFull ? 0 : 8)
        right: (barFloating || isIslands) ? barMargin : (isFull ? 0 : 8)
    }

    color: "transparent"

    // ========================================
    // Inverted Corner Windows (for full style)
    // ========================================
    PanelWindow {
        id: leftCurveWindow
        screen: bar.screen
        visible: isFull && !barFloating && !isIslands

        anchors {
            top: barPosition === "top"
            bottom: barPosition === "bottom"
            left: true
        }

        margins.top: barPosition === "top" ? barHeight : 0
        margins.bottom: barPosition === "bottom" ? barHeight : 0
        margins.left: 0

        implicitWidth: bar.curveSize
        implicitHeight: bar.curveSize
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        Canvas {
            id: leftCurveCanvas
            anchors.fill: parent

            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.fillStyle = Qt.rgba(M3Theme.m3SurfaceContainer.r, M3Theme.m3SurfaceContainer.g, M3Theme.m3SurfaceContainer.b, barOpacity);
                ctx.beginPath();
                if (barPosition === "top") {
                    ctx.moveTo(0, 0);
                    ctx.lineTo(width, 0);
                    ctx.quadraticCurveTo(0, 0, 0, height);
                } else {
                    ctx.moveTo(0, height);
                    ctx.lineTo(width, height);
                    ctx.quadraticCurveTo(0, height, 0, 0);
                }
                ctx.closePath();
                ctx.fill();
            }

            Connections {
                target: M3Theme
                function onM3SurfaceContainerChanged() {
                    leftCurveCanvas.requestPaint();
                }
            }
            Connections {
                target: bar
                function onBarPositionChanged() {
                    leftCurveCanvas.requestPaint();
                }
                function onBarOpacityChanged() {
                    leftCurveCanvas.requestPaint();
                }
            }
        }
    }

    PanelWindow {
        id: rightCurveWindow
        screen: bar.screen
        visible: isFull && !barFloating && !isIslands

        anchors {
            top: barPosition === "top"
            bottom: barPosition === "bottom"
            right: true
        }

        margins.top: barPosition === "top" ? barHeight : 0
        margins.bottom: barPosition === "bottom" ? barHeight : 0
        margins.right: 0

        implicitWidth: bar.curveSize
        implicitHeight: bar.curveSize
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        Canvas {
            id: rightCurveCanvas
            anchors.fill: parent

            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.fillStyle = Qt.rgba(M3Theme.m3SurfaceContainer.r, M3Theme.m3SurfaceContainer.g, M3Theme.m3SurfaceContainer.b, barOpacity);
                ctx.beginPath();
                if (barPosition === "top") {
                    ctx.moveTo(width, 0);
                    ctx.lineTo(0, 0);
                    ctx.quadraticCurveTo(width, 0, width, height);
                } else {
                    ctx.moveTo(width, height);
                    ctx.lineTo(0, height);
                    ctx.quadraticCurveTo(width, height, width, 0);
                }
                ctx.closePath();
                ctx.fill();
            }

            Connections {
                target: M3Theme
                function onM3SurfaceContainerChanged() {
                    rightCurveCanvas.requestPaint();
                }
            }
            Connections {
                target: bar
                function onBarPositionChanged() {
                    rightCurveCanvas.requestPaint();
                }
                function onBarOpacityChanged() {
                    rightCurveCanvas.requestPaint();
                }
            }
        }
    }

    // ========================================
    // Popup State Management
    // ========================================
    readonly property bool calendarOpen: calendarLoader.item ? calendarLoader.item.isOpen : false
    readonly property bool wifiOpen: wifiLoader.item ? wifiLoader.item.isOpen : false
    readonly property bool bluetoothOpen: bluetoothLoader.item ? bluetoothLoader.item.isOpen : false
    readonly property bool volumeOpen: volumeLoader.item ? volumeLoader.item.isOpen : false
    readonly property bool batteryOpen: batteryLoader.item ? batteryLoader.item.isOpen : false
    readonly property bool systemMonitorOpen: systemMonitorLoader.item ? systemMonitorLoader.item.isOpen : false
    readonly property bool dashboardOpen: dashboardLoader.item ? dashboardLoader.item.isOpen : false
    readonly property bool notificationOpen: notificationLoader.item ? notificationLoader.item.isOpen : false
    readonly property bool clipboardOpen: clipboardLoader.item ? clipboardLoader.item.isOpen : false
    readonly property bool systemTrayOpen: systemTrayLoader.item ? systemTrayLoader.item.isOpen : false

    function closeAllPopups() {
        // Close WiFi password dialog if open
        if (wifiPasswordDialogLoader.item) {
            wifiPasswordDialogLoader.item.close();
        }

        if (calendarLoader.item && calendarLoader.item.isOpen)
            calendarLoader.item.close();
        if (wifiLoader.item && wifiLoader.item.isOpen)
            wifiLoader.item.close();
        if (volumeLoader.item && volumeLoader.item.isOpen)
            volumeLoader.item.close();
        if (batteryLoader.item && batteryLoader.item.isOpen)
            batteryLoader.item.close();
        if (bluetoothLoader.item && bluetoothLoader.item.isOpen)
            bluetoothLoader.item.close();
        if (systemMonitorLoader.item && systemMonitorLoader.item.isOpen)
            systemMonitorLoader.item.close();
        if (dashboardLoader.item && dashboardLoader.item.isOpen)
            dashboardLoader.item.close();
        if (notificationLoader.item)
            notificationLoader.item.isOpen = false;
        if (clipboardLoader.item)
            clipboardLoader.item.isOpen = false;
        if (systemTrayLoader.item && systemTrayLoader.item.isOpen)
            systemTrayLoader.item.close();
    // if (quickActionsLoader.item && quickActionsLoader.item.isOpen) quickActionsLoader.item.close();
    }

    function togglePopup(loader, popup) {
        if (!loader.active) {
            loader.active = true;
            return;
        }
        const wasOpen = popup.isOpen;
        closeAllPopups();
        if (!wasOpen) {
            popup.isOpen = true;
        }
    }

    function toggleCalendar() {
        if (!calendarLoader.active) {
            calendarLoader.active = true;
            return;
        }
        if (calendarLoader.item.isOpen || calendarLoader.item.isClosing) {
            calendarLoader.item.close();
        } else {
            closeAllPopups();
            calendarLoader.item.open();
        }
    }

    function toggleWifi() {
        if (!wifiLoader.active) {
            wifiLoader.active = true;
            return;
        }
        if (wifiLoader.item.isOpen || wifiLoader.item.isClosing) {
            wifiLoader.item.close();
        } else {
            closeAllPopups();
            wifiLoader.item.open();
        }
    }

    function toggleBluetooth() {
        if (!bluetoothLoader.active) {
            bluetoothLoader.active = true;
            return;
        }
        if (bluetoothLoader.item.isOpen || bluetoothLoader.item.isClosing) {
            bluetoothLoader.item.close();
        } else {
            closeAllPopups();
            bluetoothLoader.item.open();
        }
    }

    function toggleVolume() {
        if (!volumeLoader.active) {
            volumeLoader.active = true;
            return;
        }
        if (volumeLoader.item.isOpen || volumeLoader.item.isClosing) {
            volumeLoader.item.close();
        } else {
            closeAllPopups();
            volumeLoader.item.open();
        }
    }

    function toggleBattery() {
        if (!batteryLoader.active) {
            batteryLoader.active = true;
            return;
        }
        if (batteryLoader.item.isOpen || batteryLoader.item.isClosing) {
            batteryLoader.item.close();
        } else {
            closeAllPopups();
            batteryLoader.item.open();
        }
    }

    function toggleSystemMonitor() {
        if (!systemMonitorLoader.active) {
            systemMonitorLoader.active = true;
            return;
        }
        if (systemMonitorLoader.item.isOpen || systemMonitorLoader.item.isClosing) {
            systemMonitorLoader.item.close();
        } else {
            closeAllPopups();
            systemMonitorLoader.item.open();
        }
    }

    function toggleDashboard() {
        if (!dashboardLoader.active) {
            dashboardLoader.active = true;
            return;
        }
        if (dashboardLoader.item.isOpen || dashboardLoader.item.isClosing) {
            dashboardLoader.item.close();
        } else {
            closeAllPopups();
            dashboardLoader.item.open();
        }
    }

    function toggleNotification() {
        if (!notificationLoader.active) {
            notificationLoader.active = true;
            return;
        }
        togglePopup(notificationLoader, notificationLoader.item);
    }

    function toggleClipboard() {
        if (!clipboardLoader.active) {
            clipboardLoader.active = true;
            return;
        }
        togglePopup(clipboardLoader, clipboardLoader.item);
    }

    function toggleSystemTray() {
        if (!systemTrayLoader.active) {
            systemTrayLoader.active = true;
            return;
        }
        if (systemTrayLoader.item.isOpen || systemTrayLoader.item.isClosing) {
            systemTrayLoader.item.close();
        } else {
            closeAllPopups();
            systemTrayLoader.item.open();
        }
    }

    // function toggleQuickActions() {
    //     if (!quickActionsLoader.active) { quickActionsLoader.active = true; return; }
    //     togglePopup(quickActionsLoader, quickActionsLoader.item);
    // }

    // ========================================
    // IPC Signal Connections
    // ========================================
    Connections {
        target: Service.IpcService

        function onOpenVolumePopup() {
            bar.toggleVolume();
        }
        function onOpenWifiPopup() {
            bar.toggleWifi();
        }
        function onOpenBluetoothPopup() {
            bar.toggleBluetooth();
        }
        function onOpenBatteryPopup() {
            bar.toggleBattery();
        }
        function onOpenDashboard() {
            bar.toggleDashboard();
        }
        function onOpenCalendar() {
            bar.toggleCalendar();
        }
        function onOpenSystemMonitor() {
            bar.toggleSystemMonitor();
        }
        function onOpenNotificationCenter() {
            bar.toggleNotification();
        }
        function onOpenClipboard() {
            bar.toggleClipboard();
        }
        function onCloseAllPopups() {
            bar.closeAllPopups();
        }
        function onReloadShell() {
            Quickshell.reload();
        }
    }

    // ========================================
    // UNIFIED BAR CONTAINER
    // ========================================
    Rectangle {
        id: barContainer
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: barPosition === "top" ? parent.top : undefined
        anchors.bottom: barPosition === "bottom" ? parent.bottom : undefined
        height: barHeight

        color: isIslands ? "transparent" : Qt.rgba(M3Theme.m3SurfaceContainer.r, M3Theme.m3SurfaceContainer.g, M3Theme.m3SurfaceContainer.b, barOpacity)
        radius: isPill || barFloating ? barHeight / 2 : 0
        border.color: barShowBorder && !isIslands ? M3Theme.m3OutlineVariant : "transparent"
        border.width: barShowBorder && (isPill || barFloating) && !isIslands ? 1 : 0

        // Shadow for floating/pill mode (hidden in islands mode)
        Rectangle {
            anchors.fill: parent
            anchors.topMargin: barPosition === "top" ? 2 : 0
            anchors.bottomMargin: barPosition === "bottom" ? 2 : 0
            radius: parent.radius
            color: Qt.rgba(0, 0, 0, 0.15)
            z: -1
            visible: (isPill || barFloating) && !isIslands
        }

        // Edit mode overlay indicator
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: "transparent"
            border.color: M3Theme.m3Primary
            border.width: isEditMode ? 2 : 0
            opacity: 0.5
            visible: isEditMode

            SequentialAnimation on opacity {
                running: isEditMode
                loops: Animation.Infinite
                NumberAnimation {
                    to: 0.3
                    duration: 800
                }
                NumberAnimation {
                    to: 0.7
                    duration: 800
                }
            }
        }

        // ========================================
        // Three-Section Layout
        // ========================================
        Item {
            id: barContent
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12

            // ========================================
            // LEFT SECTION
            // ========================================
            Row {
                id: leftSection
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: isIslands ? 6 : 8

                // Recording indicator (always first)
                // RecordingIndicator {
                //     onClicked: screenRecorderPopup.open()
                // }

                // Quick Actions button
                // Rectangle {
                //     id: quickActionsBtn
                //     width: 28
                //     height: 28
                //     radius: 14
                //     color: quickActionsMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
                //     anchors.verticalCenter: parent.verticalCenter

                //     Behavior on color { ColorAnimation { duration: M3Theme.animNormal } }

                //     Text {
                //         anchors.centerIn: parent
                //         text: "apps"
                //         font.family: "Material Symbols Outlined"
                //         font.pixelSize: 18
                //         color: M3Theme.m3OnSurfaceVariant
                //     }

                //     MouseArea {
                //         id: quickActionsMA
                //         anchors.fill: parent
                //         hoverEnabled: true
                //         cursorShape: Qt.PointingHandCursor
                //         onClicked: bar.toggleQuickActions()
                //     }
                // }

                // Left widgets
                Repeater {
                    model: Service.SettingsService.leftWidgets

                    delegate: DraggableBarWidget {
                        widgetId: modelData
                        section: "left"
                        sectionIndex: index
                        barRef: bar
                    }
                }
            }

            // Quick Actions Popup Loader
            // Loader {
            //     id: quickActionsLoader
            //     active: false
            //     asynchronous: true
            //     sourceComponent: QuickActionsPopup {
            //         barWindow: bar
            //         anchorItem: quickActionsBtn
            //     }
            //     onLoaded: item.isOpen = true
            // }

            // ========================================
            // CENTER SECTION
            // ========================================
            Item {
                id: centerSection
                anchors.centerIn: parent
                width: centerRow.implicitWidth
                implicitHeight: parent.height

                Row {
                    id: centerRow
                    anchors.centerIn: parent
                    spacing: isIslands ? 6 : 8

                    Repeater {
                        model: Service.SettingsService.centerWidgets

                        delegate: DraggableBarWidget {
                            widgetId: modelData
                            section: "center"
                            sectionIndex: index
                            barRef: bar
                        }
                    }
                }

                // Calendar popup (lazy loaded)
                Loader {
                    id: calendarLoader
                    active: false
                    asynchronous: true
                    sourceComponent: CalendarPopup {
                        barWindow: bar
                        anchorItem: {
                            var section = Service.SettingsService.getWidgetSection("clock");
                            if (section === "left") return leftSection;
                            if (section === "right") return rightSection;
                            return centerSection;
                        }
                    }
                    onLoaded: item.open()
                }
            }

            // ========================================
            // RIGHT SECTION
            // ========================================
            Row {
                id: rightSection
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: isIslands ? 6 : 4

                Repeater {
                    model: Service.SettingsService.rightWidgets

                    delegate: DraggableBarWidget {
                        widgetId: modelData
                        section: "right"
                        sectionIndex: index
                        barRef: bar
                    }
                }
            }

            // WiFi Password Dialog (separate PanelWindow for keyboard focus)
            Loader {
                id: wifiPasswordDialogLoader
                active: true
                asynchronous: true
                sourceComponent: WifiPasswordDialog {
                    parentScreen: bar.screen
                    onSubmitted: password => {
                        Service.WiFiService.connect(ssid, password);
                    }
                }
            }

            // Lazy-loaded popups
            Loader {
                id: wifiLoader
                active: false
                asynchronous: true
                sourceComponent: WifiPopup {
                    barWindow: bar
                    anchorItem: Service.SettingsService.getWidgetSection("wifi") === "left" ? leftSection : rightSection
                    passwordDialog: wifiPasswordDialogLoader.item
                }
                onLoaded: item.open()
            }

            Loader {
                id: bluetoothLoader
                active: false
                asynchronous: true
                sourceComponent: BluetoothPopup {
                    barWindow: bar
                    anchorItem: Service.SettingsService.getWidgetSection("bluetooth") === "left" ? leftSection : rightSection
                }
                onLoaded: item.open()
            }

            Loader {
                id: volumeLoader
                active: false
                asynchronous: true
                sourceComponent: VolumePopup {
                    barWindow: bar
                    anchorItem: Service.SettingsService.getWidgetSection("volume") === "left" ? leftSection : rightSection
                }
                onLoaded: item.open()
            }

            Loader {
                id: batteryLoader
                active: false
                asynchronous: true
                sourceComponent: BatteryPopup {
                    barWindow: bar
                    anchorItem: Service.SettingsService.getWidgetSection("battery") === "left" ? leftSection : rightSection
                }
                onLoaded: item.open()
            }

            Loader {
                id: dashboardLoader
                active: false
                asynchronous: true
                sourceComponent: Dashboard {
                    barWindow: bar
                    anchorItem: Service.SettingsService.getWidgetSection("dashboard") === "left" ? leftSection : rightSection
                }
                onLoaded: item.open()
            }

            Loader {
                id: systemMonitorLoader
                active: false
                asynchronous: true
                sourceComponent: SystemMonitorPopup {
                    barWindow: bar
                    anchorItem: Service.SettingsService.getWidgetSection("systemMonitor") === "left" ? leftSection : rightSection
                }
                onLoaded: item.open()
            }

            Loader {
                id: notificationLoader
                active: false
                asynchronous: true
                sourceComponent: NotificationCenterPopup {
                    barWindow: bar
                    anchorItem: Service.SettingsService.getWidgetSection("notification") === "left" ? leftSection : rightSection
                }
                onLoaded: item.isOpen = true
            }

            Loader {
                id: clipboardLoader
                active: false
                asynchronous: true
                sourceComponent: ClipboardPopup {
                    screen: bar.screen
                }
                onLoaded: item.isOpen = true
            }

            Loader {
                id: systemTrayLoader
                active: false
                asynchronous: true
                sourceComponent: BackgroundAppsPopup {
                    barWindow: bar
                    anchorItem: Service.SettingsService.getWidgetSection("systemTray") === "left" ? leftSection : rightSection
                }
                onLoaded: item.open()
            }
        }
    }

    // Screen Recorder Popup (at root level for accessibility)
    ScreenRecorderPopup {
        id: screenRecorderPopup
        screen: bar.screen
    }

    // ========================================
    // Edit Mode Floating Panel
    // ========================================
    PanelWindow {
        id: editModePanel
        screen: bar.screen
        visible: isEditMode

        anchors {
            top: barPosition === "top"
            bottom: barPosition === "bottom"
            left: true
            right: true
        }

        margins.top: barPosition === "top" ? barHeight + (barFloating ? barMargin : 0) + 12 : 0
        margins.bottom: barPosition === "bottom" ? barHeight + (barFloating ? barMargin : 0) + 12 : 0
        margins.left: Math.round((bar.screen.width - editPanelContent.implicitWidth - 32) / 2)
        margins.right: Math.round((bar.screen.width - editPanelContent.implicitWidth - 32) / 2)

        implicitWidth: editPanelContent.implicitWidth + 32
        implicitHeight: 48
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        Rectangle {
            anchors.fill: parent
            radius: 24
            color: M3Theme.m3OnSurface

            // Shadow
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 3
                radius: parent.radius
                color: Qt.rgba(0, 0, 0, 0.25)
                z: -1
            }

            Row {
                id: editPanelContent
                anchors.centerIn: parent
                spacing: 12

                // Edit mode indicator
                Row {
                    spacing: 8
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        text: "edit"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3Surface
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Edit Mode"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        color: M3Theme.m3Surface
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                // Divider
                Rectangle {
                    width: 1
                    height: 24
                    color: M3Theme.m3Surface
                    opacity: 0.3
                    anchors.verticalCenter: parent.verticalCenter
                }

                // Done button
                Rectangle {
                    width: doneRow.implicitWidth + 20
                    height: 36
                    radius: 18
                    color: doneMA.containsMouse ? M3Theme.m3PrimaryContainer : M3Theme.m3Primary
                    anchors.verticalCenter: parent.verticalCenter

                    Behavior on color {
                        ColorAnimation {
                            duration: 150
                        }
                    }

                    Row {
                        id: doneRow
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: "check"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: M3Theme.m3OnPrimary
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: "Done"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            color: M3Theme.m3OnPrimary
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        id: doneMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Service.SettingsService.setBarEditMode(false)
                    }
                }
            }
        }
    }

    // ========================================
    // Drop Zones for Drag and Drop
    // ========================================
    // ========================================
    // Section Drop Zones (for moving widgets between sections)
    // These handle drops in empty areas between/around widgets
    // ========================================
    DropArea {
        id: leftDropZone
        anchors.left: barContainer.left
        anchors.top: barContainer.top
        anchors.bottom: barContainer.bottom
        width: barContainer.width / 3
        visible: isEditMode
        z: -1
        keys: ["barWidget"]

        onDropped: function (drop) {
            if (drop.source && drop.source.dragData) {
                var widgetId = drop.source.dragData.widgetId;
                var sourceSection = drop.source.dragData.section;

                // Only act if moving to a different section
                if (sourceSection !== "left") {
                    Service.SettingsService.removeWidget(widgetId);
                    Service.SettingsService.addWidget(widgetId, "left");
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: parent.containsDrag ? Qt.rgba(M3Theme.m3Primary.r, M3Theme.m3Primary.g, M3Theme.m3Primary.b, 0.15) : "transparent"
            radius: 8
            border.color: parent.containsDrag ? M3Theme.m3Primary : "transparent"
            border.width: 2

            Text {
                anchors.centerIn: parent
                text: "← Left"
                font.family: M3Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
                color: M3Theme.m3Primary
                opacity: parent.parent.containsDrag ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 150
                    }
                }
            }
        }
    }

    DropArea {
        id: centerDropZone
        anchors.horizontalCenter: barContainer.horizontalCenter
        anchors.top: barContainer.top
        anchors.bottom: barContainer.bottom
        width: barContainer.width / 3
        visible: isEditMode
        z: -1
        keys: ["barWidget"]

        onDropped: function (drop) {
            if (drop.source && drop.source.dragData) {
                var widgetId = drop.source.dragData.widgetId;
                var sourceSection = drop.source.dragData.section;

                if (sourceSection !== "center") {
                    Service.SettingsService.removeWidget(widgetId);
                    Service.SettingsService.addWidget(widgetId, "center");
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: parent.containsDrag ? Qt.rgba(M3Theme.m3Secondary.r, M3Theme.m3Secondary.g, M3Theme.m3Secondary.b, 0.15) : "transparent"
            radius: 8
            border.color: parent.containsDrag ? M3Theme.m3Secondary : "transparent"
            border.width: 2

            Text {
                anchors.centerIn: parent
                text: "Center"
                font.family: M3Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
                color: M3Theme.m3Secondary
                opacity: parent.parent.containsDrag ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 150
                    }
                }
            }
        }
    }

    DropArea {
        id: rightDropZone
        anchors.right: barContainer.right
        anchors.top: barContainer.top
        anchors.bottom: barContainer.bottom
        width: barContainer.width / 3
        visible: isEditMode
        z: -1
        keys: ["barWidget"]

        onDropped: function (drop) {
            if (drop.source && drop.source.dragData) {
                var widgetId = drop.source.dragData.widgetId;
                var sourceSection = drop.source.dragData.section;

                if (sourceSection !== "right") {
                    Service.SettingsService.removeWidget(widgetId);
                    Service.SettingsService.addWidget(widgetId, "right");
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: parent.containsDrag ? Qt.rgba(M3Theme.m3Tertiary.r, M3Theme.m3Tertiary.g, M3Theme.m3Tertiary.b, 0.15) : "transparent"
            radius: 8
            border.color: parent.containsDrag ? M3Theme.m3Tertiary : "transparent"
            border.width: 2

            Text {
                anchors.centerIn: parent
                text: "Right →"
                font.family: M3Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
                color: M3Theme.m3Tertiary
                opacity: parent.parent.containsDrag ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 150
                    }
                }
            }
        }
    }
}
