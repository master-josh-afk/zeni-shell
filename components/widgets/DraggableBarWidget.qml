import QtQuick
import QtQuick.Layouts
import "../theme"
import "../../service" as Service
import "workspaces"
import "system"
import "media"
import "info"
import "modules"
import "layout"

Item {
    id: root

    property string widgetId: ""
    property string section: ""  // "left", "center", "right"
    property int sectionIndex: 0
    property var barRef: null

    // Drag state
    property bool isDragging: false
    property bool isEditMode: Service.SettingsService.barEditMode

    // For external access during drag operations
    property string draggedWidgetId: widgetId
    property string draggedSection: section
    property int draggedIndex: sectionIndex

    // Size based on loaded content
    implicitWidth: contentContainer.implicitWidth + (isEditMode ? 8 : 0)
    implicitHeight: 32
    height: 32

    // Make the original widget semi-transparent when dragging
    opacity: isDragging ? 0.3 : 1.0
    Behavior on opacity {
        NumberAnimation {
            duration: 150
        }
    }

    // Drop indicator - LEFT side
    Rectangle {
        id: dropIndicatorLeft
        visible: false
        width: 3
        height: parent.height - 4
        radius: 1.5
        color: M3Theme.m3Primary
        anchors.left: parent.left
        anchors.leftMargin: -5
        anchors.verticalCenter: parent.verticalCenter
        z: 100

        SequentialAnimation on opacity {
            running: dropIndicatorLeft.visible
            loops: Animation.Infinite
            NumberAnimation {
                to: 0.5
                duration: 400
            }
            NumberAnimation {
                to: 1.0
                duration: 400
            }
        }
    }

    // Drop indicator - RIGHT side
    Rectangle {
        id: dropIndicatorRight
        visible: false
        width: 3
        height: parent.height - 4
        radius: 1.5
        color: M3Theme.m3Primary
        anchors.right: parent.right
        anchors.rightMargin: -5
        anchors.verticalCenter: parent.verticalCenter
        z: 100

        SequentialAnimation on opacity {
            running: dropIndicatorRight.visible
            loops: Animation.Infinite
            NumberAnimation {
                to: 0.5
                duration: 400
            }
            NumberAnimation {
                to: 1.0
                duration: 400
            }
        }
    }

    // DropArea for receiving other widgets
    DropArea {
        id: widgetDropArea
        anchors.fill: parent
        enabled: isEditMode
        keys: ["barWidget"]
        z: 100  // Higher z to take priority over section drop zones

        property bool dropOnLeft: false

        onPositionChanged: function (drag) {
            dropOnLeft = drag.x < width / 2;
            dropIndicatorLeft.visible = dropOnLeft;
            dropIndicatorRight.visible = !dropOnLeft;
        }

        onExited: {
            dropIndicatorLeft.visible = false;
            dropIndicatorRight.visible = false;
        }

        onDropped: function (drop) {
            dropIndicatorLeft.visible = false;
            dropIndicatorRight.visible = false;

            if (drop.source && drop.source.dragData) {
                var sourceData = drop.source.dragData;
                var sourceWidgetId = sourceData.widgetId;
                var sourceSection = sourceData.section;
                var sourceIndex = sourceData.index;
                
                // Capture target info before any changes
                var targetSection = root.section;
                var targetIndex = root.sectionIndex;

                // Don't do anything if dropping on self
                if (sourceWidgetId === root.widgetId) {
                    drop.accept();
                    return;
                }

                if (!dropOnLeft) {
                    targetIndex = targetIndex + 1;
                }

                // If moving within the same section and source is before target, adjust index
                if (sourceSection === targetSection && sourceIndex < targetIndex) {
                    targetIndex--;
                }

                // Get the target list
                var list;
                switch (targetSection) {
                case "left":
                    list = Service.SettingsService.leftWidgets.slice();
                    break;
                case "center":
                    list = Service.SettingsService.centerWidgets.slice();
                    break;
                case "right":
                    list = Service.SettingsService.rightWidgets.slice();
                    break;
                default:
                    drop.accept();
                    return;
                }

                // Remove from source section first
                Service.SettingsService.removeWidget(sourceWidgetId);
                
                // Re-fetch the list after removal (it may have changed)
                switch (targetSection) {
                case "left":
                    list = Service.SettingsService.leftWidgets.slice();
                    break;
                case "center":
                    list = Service.SettingsService.centerWidgets.slice();
                    break;
                case "right":
                    list = Service.SettingsService.rightWidgets.slice();
                    break;
                }

                // Clamp index
                targetIndex = Math.max(0, Math.min(targetIndex, list.length));

                // Insert at position
                list.splice(targetIndex, 0, sourceWidgetId);

                // Update the appropriate list
                switch (targetSection) {
                case "left":
                    Service.SettingsService.setLeftWidgets(list);
                    break;
                case "center":
                    Service.SettingsService.setCenterWidgets(list);
                    break;
                case "right":
                    Service.SettingsService.setRightWidgets(list);
                    break;
                }
                
                // Accept the drop to prevent section zones from also handling it
                drop.accept();
            }
        }
    }

    // Visual feedback container
    Rectangle {
        id: contentContainer
        anchors.fill: parent
        color: "transparent"
        radius: 4

        // Edit mode visual indicators
        Rectangle {
            anchors.fill: parent
            color: (isEditMode && dragArea.containsMouse && !isDragging) ? Qt.rgba(M3Theme.m3Primary.r, M3Theme.m3Primary.g, M3Theme.m3Primary.b, 0.1) : "transparent"
            radius: 6
            border.color: isEditMode ? M3Theme.m3OutlineVariant : "transparent"
            border.width: isEditMode ? 1 : 0

            Behavior on color {
                ColorAnimation {
                    duration: 150
                }
            }
            Behavior on border.color {
                ColorAnimation {
                    duration: 150
                }
            }
        }

        // Drag handle indicator (visible in edit mode)
        Rectangle {
            id: dragHandle
            visible: isEditMode
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 2
            width: 4
            height: 16
            radius: 2
            color: dragArea.containsMouse || isDragging ? M3Theme.m3Primary : M3Theme.m3OutlineVariant
            opacity: 0.6

            Behavior on color {
                ColorAnimation {
                    duration: 150
                }
            }
        }

        // Widget loader
        Loader {
            id: loader
            anchors.left: isEditMode ? dragHandle.right : parent.left
            anchors.leftMargin: isEditMode ? 4 : 0
            anchors.verticalCenter: parent.verticalCenter
            active: widgetId !== ""
            asynchronous: true

            sourceComponent: {
                switch (widgetId) {
                case "workspaces":
                    return workspacesComponent;
                case "systemMonitor":
                    return systemMonitorComponent;
                case "music":
                    return musicComponent;
                case "activeWindow":
                    return activeWindowComponent;
                case "clock":
                    return clockComponent;
                case "centerDisplay":
                    return centerDisplayComponent;
                case "wifi":
                    return wifiComponent;
                case "bluetooth":
                    return bluetoothComponent;
                case "volume":
                    return volumeComponent;
                case "battery":
                    return batteryComponent;
                case "dashboard":
                    return dashboardComponent;
                case "notification":
                    return notificationComponent;
                case "clipboard":
                    return clipboardComponent;
                case "screenRecorder":
                    return screenRecordComponent;
                case "systemTray":
                    return systemTrayComponent;
                case "spacer":
                    return spacerComponent;
                default:
                    return null;
                }
            }
        }

        implicitWidth: loader.item ? (loader.item.implicitWidth || loader.item.width || 0) + (isEditMode ? 12 : 0) : 0
    }

    // Mouse area for drag handling - only active in edit mode
    MouseArea {
        id: dragArea
        anchors.fill: parent
        enabled: isEditMode
        visible: isEditMode
        hoverEnabled: isEditMode
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor

        property point startPos: Qt.point(0, 0)

        onPressed: function (mouse) {
            startPos = Qt.point(mouse.x, mouse.y);
        }

        onPositionChanged: function (mouse) {
            if (isEditMode && pressed) {
                var dx = mouse.x - startPos.x;
                var dy = mouse.y - startPos.y;
                var distance = Math.sqrt(dx * dx + dy * dy);

                if (!root.isDragging && distance > 5) {
                    // Start dragging
                    root.isDragging = true;
                    floatingProxy.visible = true;
                    floatingProxy.Drag.active = true;
                }

                if (root.isDragging) {
                    // Map mouse position to the floating proxy's parent coordinate system
                    var posInParent = root.mapToItem(floatingProxy.parent, mouse.x, mouse.y);
                    floatingProxy.x = posInParent.x - floatingProxy.width / 2;
                    floatingProxy.y = posInParent.y - floatingProxy.height / 2;
                }
            }
        }

        onReleased: {
            if (root.isDragging) {
                floatingProxy.Drag.drop();
                floatingProxy.Drag.active = false;
                floatingProxy.visible = false;
                root.isDragging = false;
            }
        }

        onCanceled: {
            floatingProxy.Drag.active = false;
            floatingProxy.visible = false;
            root.isDragging = false;
        }
    }

    // Floating drag proxy - this follows the cursor during drag
    Rectangle {
        id: floatingProxy
        visible: false
        width: Math.max(contentContainer.implicitWidth + 16, 80)
        height: 36
        radius: 8
        color: Qt.rgba(M3Theme.m3SurfaceContainerHighest.r, M3Theme.m3SurfaceContainerHighest.g, M3Theme.m3SurfaceContainerHighest.b, 0.95)
        border.color: M3Theme.m3Primary
        border.width: 2
        z: 9999

        // Reparent to parent Item for proper positioning (not PanelWindow)
        parent: root.parent

        // Data for drop targets
        property var dragData: ({
                widgetId: root.widgetId,
                section: root.section,
                index: root.sectionIndex
            })

        Drag.active: false
        Drag.source: floatingProxy
        Drag.hotSpot.x: width / 2
        Drag.hotSpot.y: height / 2
        Drag.keys: ["barWidget"]

        // Subtle shadow effect
        Rectangle {
            anchors.fill: parent
            anchors.margins: -2
            radius: parent.radius + 2
            color: "transparent"
            border.color: Qt.rgba(0, 0, 0, 0.3)
            border.width: 4
            z: -1
        }

        // Widget info during drag
        Row {
            anchors.centerIn: parent
            spacing: 8

            Text {
                text: Service.BarWidgetRegistry.getWidgetIcon(root.widgetId)
                font.family: "Material Symbols Outlined"
                font.pixelSize: 18
                color: M3Theme.m3Primary
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: Service.BarWidgetRegistry.getWidgetName(root.widgetId)
                font.family: M3Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
                color: M3Theme.m3OnSurface
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // Scale animation when appearing
        scale: Drag.active ? 1.0 : 0.8
        Behavior on scale {
            NumberAnimation {
                duration: 150
                easing.type: Easing.OutBack
            }
        }
    }

    // Helper function to insert widget at specific index
    function insertWidgetAt(widgetId, targetSection, targetIndex) {
        var list;
        switch (targetSection) {
        case "left":
            list = Service.SettingsService.leftWidgets.slice();
            break;
        case "center":
            list = Service.SettingsService.centerWidgets.slice();
            break;
        case "right":
            list = Service.SettingsService.rightWidgets.slice();
            break;
        default:
            return;
        }

        // Clamp index
        targetIndex = Math.max(0, Math.min(targetIndex, list.length));

        // Insert at position
        list.splice(targetIndex, 0, widgetId);

        // Update the appropriate list
        switch (targetSection) {
        case "left":
            Service.SettingsService.setLeftWidgets(list);
            break;
        case "center":
            Service.SettingsService.setCenterWidgets(list);
            break;
        case "right":
            Service.SettingsService.setRightWidgets(list);
            break;
        }
    }

    // ========================================
    // Widget Components
    // ========================================
    Component {
        id: workspacesComponent
        WorkspacesBarWidget {}
    }

    Component {
        id: systemMonitorComponent
        SystemMonitorWidget {
            includePopup: false
            onClicked: {
                if (root.barRef && typeof root.barRef.toggleSystemMonitor === "function") {
                    root.barRef.toggleSystemMonitor();
                }
            }
        }
    }

    Component {
        id: musicComponent
        MusicWidget {}
    }

    Component {
        id: activeWindowComponent
        ActiveWindowBarWidget {}
    }

    Component {
        id: clockComponent
        ClockBarWidget {
            isOpen: root.barRef ? root.barRef.calendarOpen : false
            onClicked: {
                if (root.barRef && typeof root.barRef.toggleCalendar === "function") {
                    root.barRef.toggleCalendar();
                }
            }
        }
    }

    Component {
        id: centerDisplayComponent
        CenterDisplayWidget {
            isOpen: root.barRef ? root.barRef.calendarOpen : false
            onClicked: {
                if (root.barRef && typeof root.barRef.toggleCalendar === "function") {
                    root.barRef.toggleCalendar();
                }
            }
        }
    }

    Component {
        id: wifiComponent
        WifiBarWidget {
            isOpen: root.barRef ? root.barRef.wifiOpen : false
            onClicked: {
                if (root.barRef && typeof root.barRef.toggleWifi === "function") {
                    root.barRef.toggleWifi();
                }
            }
        }
    }

    Component {
        id: bluetoothComponent
        BluetoothBarWidget {
            isOpen: root.barRef ? root.barRef.bluetoothOpen : false
            onClicked: {
                if (root.barRef && typeof root.barRef.toggleBluetooth === "function") {
                    root.barRef.toggleBluetooth();
                }
            }
        }
    }

    Component {
        id: volumeComponent
        VolumeBarWidget {
            isOpen: root.barRef ? root.barRef.volumeOpen : false
            onClicked: {
                if (root.barRef && typeof root.barRef.toggleVolume === "function") {
                    root.barRef.toggleVolume();
                }
            }
        }
    }

    Component {
        id: batteryComponent
        BatteryBarWidget {
            isOpen: root.barRef ? root.barRef.batteryOpen : false
            onClicked: {
                if (root.barRef && typeof root.barRef.toggleBattery === "function") {
                    root.barRef.toggleBattery();
                }
            }
        }
    }

    Component {
        id: dashboardComponent
        DashboardBarWidget {
            isOpen: root.barRef ? root.barRef.dashboardOpen : false
            onClicked: {
                if (root.barRef && typeof root.barRef.toggleDashboard === "function") {
                    root.barRef.toggleDashboard();
                }
            }
        }
    }

    Component {
        id: notificationComponent
        NotificationBarWidget {
            isOpen: root.barRef ? root.barRef.notificationOpen : false
            onClicked: {
                if (root.barRef && typeof root.barRef.toggleNotification === "function") {
                    root.barRef.toggleNotification();
                }
            }
        }
    }

    Component {
        id: clipboardComponent
        ClipboardBarWidget {
            isOpen: root.barRef ? root.barRef.clipboardOpen : false
            onClicked: {
                if (root.barRef && typeof root.barRef.toggleClipboard === "function") {
                    root.barRef.toggleClipboard();
                }
            }
        }
    }

    Component {
        id: screenRecordComponent
        ScreenRecordBarWidget {
            onClicked: {
                if (root.barRef && root.barRef.screenRecorderPopup) {
                    root.barRef.screenRecorderPopup.toggle();
                }
            }
        }
    }

    Component {
        id: systemTrayComponent
        RunningAppsWidget {
            isOpen: root.barRef ? root.barRef.systemTrayOpen : false
            onClicked: {
                if (root.barRef && typeof root.barRef.toggleSystemTray === "function") {
                    root.barRef.toggleSystemTray();
                }
            }
        }
    }

    Component {
        id: spacerComponent
        Item {
            implicitWidth: 16
            implicitHeight: 32

            // Visual indicator in edit mode
            Rectangle {
                visible: root.isEditMode
                anchors.centerIn: parent
                width: 2
                height: 16
                radius: 1
                color: M3Theme.m3OutlineVariant
                opacity: 0.5
            }
        }
    }
}
