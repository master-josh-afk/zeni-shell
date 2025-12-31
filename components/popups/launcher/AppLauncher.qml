import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../../service" as Service

PanelWindow {
    id: launcher

    property bool isOpen: false
    property string searchQuery: ""
    property var allApps: []
    property var filteredApps: []
    property int selectedIndex: 0

    visible: isOpen
    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Component.onCompleted: Qt.callLater(loadApps)

    Connections {
        target: DesktopEntries.applications
        function onValuesChanged() { Qt.callLater(loadApps); }
    }

    function loadApps() {
        let apps = [];
        const values = DesktopEntries.applications.values;
        console.log("[Launcher] Loading apps, count:", values.length);
        for (let i = 0; i < values.length; i++) apps.push(values[i]);
        apps.sort((a, b) => a.name.localeCompare(b.name));
        allApps = apps;
        filterApps();
    }

    function filterApps() {
        if (searchQuery === "") {
            filteredApps = allApps;
        } else {
            const q = searchQuery.toLowerCase();
            filteredApps = allApps.filter(app => 
                (app.name && app.name.toLowerCase().includes(q)) ||
                (app.comment && app.comment.toLowerCase().includes(q))
            );
        }
        selectedIndex = 0;
    }

    function getPinnedApps() {
        const ids = Service.SettingsService.pinnedApps || [];
        return allApps.filter(app => ids.includes(app.id) || ids.includes(app.name));
    }

    function isAppPinned(app) {
        const ids = Service.SettingsService.pinnedApps || [];
        return ids.includes(app.id) || ids.includes(app.name);
    }

    function togglePin(app) {
        if (!Service.SettingsService.isLoaded) return;
        let ids = (Service.SettingsService.pinnedApps || []).slice();
        const appId = app.id || app.name;
        const idx = ids.indexOf(appId);
        if (idx >= 0) {
            ids.splice(idx, 1);
        } else {
            if (ids.length >= 5) return; // Max 5 pinned apps
            ids.push(appId);
        }
        Service.SettingsService.setPinnedApps(ids);
    }

    function open() {
        searchQuery = "";
        searchField.text = "";
        selectedIndex = 0;
        filterApps();
        isOpen = true;
        Qt.callLater(() => searchField.forceActiveFocus());
    }

    function close() { isOpen = false; }

    function launch(app) { app.execute(); close(); }

    // Backdrop
    Rectangle {
        anchors.fill: parent
        color: "#000"
        opacity: launcher.isOpen ? 0.6 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
        MouseArea { anchors.fill: parent; onClicked: launcher.close() }
    }

    // Main popup
    Rectangle {
        id: popup
        anchors.centerIn: parent
        width: 420
        height: 520
        radius: 24
        color: M3Theme.m3SurfaceContainer
        opacity: launcher.isOpen ? 1 : 0
        scale: launcher.isOpen ? 1 : 0.95
        Behavior on opacity { NumberAnimation { duration: 150 } }
        Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            // Search
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                radius: 22
                color: M3Theme.m3SurfaceContainerHigh

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 10

                    Text {
                        text: "search"
                        font.family: M3Theme.iconFont
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    TextInput {
                        id: searchField
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        color: M3Theme.m3OnSurface
                        clip: true
                        onTextChanged: { launcher.searchQuery = text; launcher.filterApps(); }
                        Keys.onEscapePressed: launcher.close()
                        Keys.onReturnPressed: if (launcher.filteredApps.length > 0) launcher.launch(launcher.filteredApps[launcher.selectedIndex])
                        Keys.onDownPressed: {
                            launcher.selectedIndex = Math.min(launcher.selectedIndex + 1, launcher.filteredApps.length - 1);
                            appsList.positionViewAtIndex(launcher.selectedIndex, ListView.Contain);
                        }
                        Keys.onUpPressed: {
                            launcher.selectedIndex = Math.max(launcher.selectedIndex - 1, 0);
                            appsList.positionViewAtIndex(launcher.selectedIndex, ListView.Contain);
                        }

                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: "Search apps..."
                            font: parent.font
                            color: M3Theme.m3OnSurfaceVariant
                            opacity: 0.5
                            visible: !parent.text
                        }
                    }
                }
            }

            // Pinned section
            Column {
                Layout.fillWidth: true
                spacing: 8
                visible: launcher.searchQuery === "" && launcher.getPinnedApps().length > 0

                Text {
                    text: "Pinned"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurfaceVariant
                    opacity: 0.7
                }

                Flow {
                    width: parent.width
                    spacing: 4

                    Repeater {
                        model: launcher.getPinnedApps()

                        Rectangle {
                            width: 64
                            height: 64
                            radius: 12
                            color: pma.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                            Column {
                                anchors.centerIn: parent
                                spacing: 4

                                Image {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 36
                                    height: 36
                                    source: modelData.icon ? Quickshell.iconPath(modelData.icon, true) : ""
                                    sourceSize: Qt.size(36, 36)
                                    asynchronous: true
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 58
                                    text: modelData.name || ""
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 9
                                    color: M3Theme.m3OnSurface
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                id: pma
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: mouse => mouse.button === Qt.RightButton ? launcher.togglePin(modelData) : launcher.launch(modelData)
                            }
                        }
                    }
                }
            }

            // Divider
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: M3Theme.m3OutlineVariant
                opacity: 0.3
                visible: launcher.searchQuery === "" && launcher.getPinnedApps().length > 0
            }

            // Apps list header
            Text {
                text: launcher.searchQuery ? "Results (" + launcher.filteredApps.length + ")" : "All Apps (" + launcher.filteredApps.length + ")"
                font.family: M3Theme.fontFamily
                font.pixelSize: 11
                font.weight: Font.Medium
                color: M3Theme.m3OnSurfaceVariant
                opacity: 0.7
            }

            // Apps list
            ListView {
                id: appsList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 2
                model: launcher.filteredApps
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    width: appsList.width
                    height: 52
                    radius: 10
                    color: index === launcher.selectedIndex ? M3Theme.m3SecondaryContainer : 
                           (ma.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent")

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 10

                        Image {
                            Layout.preferredWidth: 32
                            Layout.preferredHeight: 32
                            source: modelData.icon ? Quickshell.iconPath(modelData.icon, true) : ""
                            sourceSize: Qt.size(32, 32)
                            asynchronous: true
                        }

                        Column {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                width: parent.width
                                text: modelData.name || ""
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 13
                                font.weight: Font.Medium
                                color: index === launcher.selectedIndex ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface
                                elide: Text.ElideRight
                            }

                            Text {
                                width: parent.width
                                text: modelData.comment || modelData.genericName || ""
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 10
                                color: index === launcher.selectedIndex ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurfaceVariant
                                opacity: 0.7
                                elide: Text.ElideRight
                                visible: text.length > 0
                            }
                        }

                        Text {
                            text: "push_pin"
                            font.family: M3Theme.iconFont
                            font.pixelSize: 14
                            color: launcher.isAppPinned(modelData) ? M3Theme.m3Primary : M3Theme.m3OnSurfaceVariant
                            opacity: launcher.isAppPinned(modelData) || ma.containsMouse ? 1 : 0
                            rotation: launcher.isAppPinned(modelData) ? 0 : 45

                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -6
                                cursorShape: Qt.PointingHandCursor
                                onClicked: launcher.togglePin(modelData)
                            }
                        }
                    }

                    MouseArea {
                        id: ma
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        z: -1
                        onClicked: launcher.launch(modelData)
                        onEntered: launcher.selectedIndex = index
                    }

                    Component.onCompleted: if (index === launcher.selectedIndex) appsList.positionViewAtIndex(index, ListView.Contain)
                }
            }

            // Footer
            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Row {
                    spacing: 4
                    Rectangle { width: 18; height: 14; radius: 3; color: M3Theme.m3SurfaceContainerHigh
                        Text { anchors.centerIn: parent; text: "↵"; font.pixelSize: 8; color: M3Theme.m3OnSurfaceVariant }
                    }
                    Text { text: "Open"; font.family: M3Theme.fontFamily; font.pixelSize: 10; color: M3Theme.m3OnSurfaceVariant }
                }

                Row {
                    spacing: 4
                    Rectangle { width: 22; height: 14; radius: 3; color: M3Theme.m3SurfaceContainerHigh
                        Text { anchors.centerIn: parent; text: "Esc"; font.pixelSize: 7; color: M3Theme.m3OnSurfaceVariant }
                    }
                    Text { text: "Close"; font.family: M3Theme.fontFamily; font.pixelSize: 10; color: M3Theme.m3OnSurfaceVariant }
                }

                Row {
                    spacing: 4
                    Text { text: "push_pin"; font.family: M3Theme.iconFont; font.pixelSize: 11; color: M3Theme.m3OnSurfaceVariant }
                    Text { text: "Right-click to pin"; font.family: M3Theme.fontFamily; font.pixelSize: 10; color: M3Theme.m3OnSurfaceVariant }
                }
            }
        }
    }
}
