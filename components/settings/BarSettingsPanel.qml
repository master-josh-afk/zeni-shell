import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import "../theme"
import "../ui" as UI
import "../../service" as Service

ColumnLayout {
    id: root
    spacing: 16

    // ========================================
    // Position & Layout Card
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: positionContent.implicitHeight + 40
        radius: 16
        color: M3Theme.m3SurfaceContainer

        ColumnLayout {
            id: positionContent
            anchors.fill: parent
            anchors.margins: 20
            spacing: 20

            // Section Title
            RowLayout {
                spacing: 8
                Text {
                    text: "layers"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 18
                    color: M3Theme.m3Primary
                }
                Text {
                    text: "Position & Layout"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: M3Theme.m3OnSurface
                }
            }

            // Position Toggle
            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Text {
                    text: "Position"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                }

                Item {
                    Layout.fillWidth: true
                }

                // Segmented button for position
                Rectangle {
                    width: 180
                    height: 40
                    radius: 20
                    color: M3Theme.m3SurfaceContainerHigh
                    border.color: M3Theme.m3OutlineVariant
                    border.width: 1

                    Row {
                        anchors.fill: parent
                        anchors.margins: 4

                        Repeater {
                            model: [
                                {
                                    value: "top",
                                    label: "Top",
                                    icon: "vertical_align_top"
                                },
                                {
                                    value: "bottom",
                                    label: "Bottom",
                                    icon: "vertical_align_bottom"
                                }
                            ]

                            Rectangle {
                                width: (parent.width) / 2
                                height: parent.height
                                radius: 16
                                color: Service.SettingsService.barPosition === modelData.value ? M3Theme.m3Primary : "transparent"

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 200
                                    }
                                }

                                Row {
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Text {
                                        text: modelData.icon
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 16
                                        color: Service.SettingsService.barPosition === modelData.value ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                                        anchors.verticalCenter: parent.verticalCenter
                                    }

                                    Text {
                                        text: modelData.label
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 13
                                        font.weight: Font.Medium
                                        color: Service.SettingsService.barPosition === modelData.value ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Service.SettingsService.setBarPosition(modelData.value)
                                }
                            }
                        }
                    }
                }
            }

            // Height Slider
            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Text {
                    text: "Height"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                }

                Item {
                    Layout.fillWidth: true
                }

                UI.Slider {
                    Layout.preferredWidth: 200
                    from: 28
                    to: 56
                    stepSize: 2
                    value: Service.SettingsService.barHeight
                    onMoved: function (val) {
                        Service.SettingsService.setBarHeight(val);
                    }
                }

                Rectangle {
                    width: 48
                    height: 28
                    radius: 8
                    color: M3Theme.m3SurfaceContainerHigh

                    Text {
                        anchors.centerIn: parent
                        text: Service.SettingsService.barHeight + "px"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }
            }

            // Floating Toggle
            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Text {
                    text: "Floating Bar"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                }

                Item {
                    Layout.fillWidth: true
                }

                UI.Switch {
                    checked: Service.SettingsService.barFloating
                    onToggled: function (checked) {
                        Service.SettingsService.setBarFloating(checked);
                    }
                }
            }

            // Margin Slider (only when floating)
            RowLayout {
                Layout.fillWidth: true
                spacing: 16
                visible: Service.SettingsService.barFloating
                opacity: visible ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                    }
                }

                Text {
                    text: "Margin"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                }

                Item {
                    Layout.fillWidth: true
                }

                UI.Slider {
                    Layout.preferredWidth: 200
                    from: 4
                    to: 24
                    stepSize: 2
                    value: Service.SettingsService.barMargin
                    onMoved: function (val) {
                        Service.SettingsService.setBarMargin(val);
                    }
                }

                Rectangle {
                    width: 48
                    height: 28
                    radius: 8
                    color: M3Theme.m3SurfaceContainerHigh

                    Text {
                        anchors.centerIn: parent
                        text: Service.SettingsService.barMargin + "px"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }
            }
        }
    }

    // ========================================
    // Appearance Card
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: appearanceContent.implicitHeight + 40
        radius: 16
        color: M3Theme.m3SurfaceContainer

        ColumnLayout {
            id: appearanceContent
            anchors.fill: parent
            anchors.margins: 20
            spacing: 20

            // Section Title
            RowLayout {
                spacing: 8
                Text {
                    text: "palette"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 18
                    color: M3Theme.m3Primary
                }
                Text {
                    text: "Appearance"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: M3Theme.m3OnSurface
                }
            }

            // Opacity Slider
            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Text {
                    text: "Opacity"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                }

                Item {
                    Layout.fillWidth: true
                }

                UI.Slider {
                    Layout.preferredWidth: 200
                    from: 0
                    to: 100
                    stepSize: 5
                    value: Math.round(Service.SettingsService.barOpacity * 100)
                    onMoved: function (val) {
                        Service.SettingsService.setBarOpacity(val / 100);
                    }
                }

                Rectangle {
                    width: 48
                    height: 28
                    radius: 8
                    color: M3Theme.m3SurfaceContainerHigh

                    Text {
                        anchors.centerIn: parent
                        text: Math.round(Service.SettingsService.barOpacity * 100) + "%"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }
            }

            // Show Border Toggle
            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Text {
                    text: "Show Border"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                }

                Item {
                    Layout.fillWidth: true
                }

                UI.Switch {
                    checked: Service.SettingsService.barShowBorder
                    onToggled: function (checked) {
                        Service.SettingsService.setBarShowBorder(checked);
                    }
                }
            }

            // Show Widget Backgrounds Toggle
            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Column {
                    spacing: 2
                    Text {
                        text: "Widget Backgrounds"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        color: M3Theme.m3OnSurface
                    }
                    Text {
                        text: "Show pill backgrounds on widgets"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                UI.Switch {
                    checked: Service.SettingsService.showWidgetBackground
                    onToggled: function (checked) {
                        Service.SettingsService.setShowWidgetBackground(checked);
                    }
                }
            }
        }
    }

    // ========================================
    // Workspace Settings Card
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: workspaceContent.implicitHeight + 40
        radius: 16
        color: M3Theme.m3SurfaceContainer

        ColumnLayout {
            id: workspaceContent
            anchors.fill: parent
            anchors.margins: 20
            spacing: 20

            // Section Title
            RowLayout {
                spacing: 8
                Text {
                    text: "space_dashboard"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 18
                    color: M3Theme.m3Primary
                }
                Text {
                    text: "Workspace Indicator"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: M3Theme.m3OnSurface
                }
            }

            // Label Style Toggle (Numbers vs Letters)
            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Text {
                    text: "Label Style"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                }

                Item {
                    Layout.fillWidth: true
                }

                // Segmented button for label style
                Rectangle {
                    width: 180
                    height: 40
                    radius: 20
                    color: M3Theme.m3SurfaceContainerHigh
                    border.color: M3Theme.m3OutlineVariant
                    border.width: 1

                    Row {
                        anchors.fill: parent
                        anchors.margins: 4

                        Repeater {
                            model: [
                                {
                                    value: "numbers",
                                    label: "123",
                                    icon: "123"
                                },
                                {
                                    value: "letters",
                                    label: "ABC",
                                    icon: "abc"
                                }
                            ]

                            Rectangle {
                                width: (parent.width) / 2
                                height: parent.height
                                radius: 16
                                color: Service.SettingsService.workspaceLabelStyle === modelData.value ? M3Theme.m3Primary : "transparent"

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 200
                                    }
                                }

                                Row {
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Text {
                                        text: modelData.label
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 14
                                        font.weight: Font.Medium
                                        color: Service.SettingsService.workspaceLabelStyle === modelData.value ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Service.SettingsService.setWorkspaceLabelStyle(modelData.value)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ========================================
    // System Monitor Settings Card
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: sysMonitorContent.implicitHeight + 40
        radius: 16
        color: M3Theme.m3SurfaceContainer

        ColumnLayout {
            id: sysMonitorContent
            anchors.fill: parent
            anchors.margins: 20
            spacing: 20

            // Section Title
            RowLayout {
                spacing: 8
                Text {
                    text: "monitoring"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 18
                    color: M3Theme.m3Primary
                }
                Text {
                    text: "System Monitor"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: M3Theme.m3OnSurface
                }
            }

            // Use Colors Toggle
            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                Column {
                    spacing: 2
                    Text {
                        text: "Color Indicators"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        color: M3Theme.m3OnSurface
                    }
                    Text {
                        text: "Show colored text based on usage level"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }

                Item { Layout.fillWidth: true }

                UI.Switch {
                    checked: Service.SettingsService.sysMonitorUseColors
                    onToggled: function(checked) {
                        Service.SettingsService.setSysMonitorUseColors(checked);
                    }
                }
            }

            // Color settings (only visible when colors enabled)
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 12
                visible: Service.SettingsService.sysMonitorUseColors
                opacity: visible ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: 200 } }

                // Normal Color
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Text {
                        text: "Normal (< 60%)"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        width: 32
                        height: 32
                        radius: 16
                        color: Service.SettingsService.sysMonitorNormalColor
                        border.color: M3Theme.m3OutlineVariant
                        border.width: 1
                    }

                    Rectangle {
                        width: 90
                        height: 32
                        radius: 8
                        color: M3Theme.m3SurfaceContainerHigh
                        border.color: normalInput.activeFocus ? M3Theme.m3Primary : M3Theme.m3OutlineVariant
                        border.width: normalInput.activeFocus ? 2 : 1

                        TextInput {
                            id: normalInput
                            anchors.fill: parent
                            anchors.margins: 8
                            text: Service.SettingsService.sysMonitorNormalColor
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            color: M3Theme.m3OnSurface
                            verticalAlignment: Text.AlignVCenter
                            selectByMouse: true
                            onEditingFinished: {
                                if (text.match(/^#[0-9A-Fa-f]{6}$/)) {
                                    Service.SettingsService.setSysMonitorNormalColor(text);
                                } else {
                                    text = Service.SettingsService.sysMonitorNormalColor;
                                }
                            }
                        }
                    }
                }

                // Warning Color
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Text {
                        text: "Warning (60-80%)"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        width: 32
                        height: 32
                        radius: 16
                        color: Service.SettingsService.sysMonitorWarningColor
                        border.color: M3Theme.m3OutlineVariant
                        border.width: 1
                    }

                    Rectangle {
                        width: 90
                        height: 32
                        radius: 8
                        color: M3Theme.m3SurfaceContainerHigh
                        border.color: warningInput.activeFocus ? M3Theme.m3Primary : M3Theme.m3OutlineVariant
                        border.width: warningInput.activeFocus ? 2 : 1

                        TextInput {
                            id: warningInput
                            anchors.fill: parent
                            anchors.margins: 8
                            text: Service.SettingsService.sysMonitorWarningColor
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            color: M3Theme.m3OnSurface
                            verticalAlignment: Text.AlignVCenter
                            selectByMouse: true
                            onEditingFinished: {
                                if (text.match(/^#[0-9A-Fa-f]{6}$/)) {
                                    Service.SettingsService.setSysMonitorWarningColor(text);
                                } else {
                                    text = Service.SettingsService.sysMonitorWarningColor;
                                }
                            }
                        }
                    }
                }

                // Critical Color
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Text {
                        text: "Critical (> 80%)"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        width: 32
                        height: 32
                        radius: 16
                        color: Service.SettingsService.sysMonitorCriticalColor
                        border.color: M3Theme.m3OutlineVariant
                        border.width: 1
                    }

                    Rectangle {
                        width: 90
                        height: 32
                        radius: 8
                        color: M3Theme.m3SurfaceContainerHigh
                        border.color: criticalInput.activeFocus ? M3Theme.m3Primary : M3Theme.m3OutlineVariant
                        border.width: criticalInput.activeFocus ? 2 : 1

                        TextInput {
                            id: criticalInput
                            anchors.fill: parent
                            anchors.margins: 8
                            text: Service.SettingsService.sysMonitorCriticalColor
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            color: M3Theme.m3OnSurface
                            verticalAlignment: Text.AlignVCenter
                            selectByMouse: true
                            onEditingFinished: {
                                if (text.match(/^#[0-9A-Fa-f]{6}$/)) {
                                    Service.SettingsService.setSysMonitorCriticalColor(text);
                                } else {
                                    text = Service.SettingsService.sysMonitorCriticalColor;
                                }
                            }
                        }
                    }
                }

                // Preset Colors Row
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 8
                    spacing: 8

                    Text {
                        text: "Presets:"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Repeater {
                        model: [
                            { name: "Default", normal: "#4ade80", warning: "#fbbf24", critical: "#f87171" },
                            { name: "Blue", normal: "#60a5fa", warning: "#a78bfa", critical: "#f472b6" },
                            { name: "Mono", normal: "#a1a1aa", warning: "#d4d4d8", critical: "#fafafa" }
                        ]

                        Rectangle {
                            width: presetRow.implicitWidth + 16
                            height: 28
                            radius: 14
                            color: presetMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh
                            border.color: M3Theme.m3OutlineVariant
                            border.width: 1

                            Row {
                                id: presetRow
                                anchors.centerIn: parent
                                spacing: 4

                                Rectangle { width: 10; height: 10; radius: 5; color: modelData.normal }
                                Rectangle { width: 10; height: 10; radius: 5; color: modelData.warning }
                                Rectangle { width: 10; height: 10; radius: 5; color: modelData.critical }

                                Text {
                                    text: modelData.name
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 11
                                    color: M3Theme.m3OnSurfaceVariant
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            MouseArea {
                                id: presetMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Service.SettingsService.setSysMonitorNormalColor(modelData.normal);
                                    Service.SettingsService.setSysMonitorWarningColor(modelData.warning);
                                    Service.SettingsService.setSysMonitorCriticalColor(modelData.critical);
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ========================================
    // Widget Editor Card
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: widgetContent.implicitHeight + 40
        radius: 16
        color: M3Theme.m3SurfaceContainer

        ColumnLayout {
            id: widgetContent
            anchors.fill: parent
            anchors.margins: 20
            spacing: 20

            // Section Title
            RowLayout {
                spacing: 8
                Text {
                    text: "widgets"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 18
                    color: M3Theme.m3Primary
                }
                Text {
                    text: "Widget Layout"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: M3Theme.m3OnSurface
                }
            }

            // Description
            Text {
                Layout.fillWidth: true
                text: "Arrange widgets in three sections. Use Edit Mode to drag and reorder widgets directly on the bar."
                font.family: M3Theme.fontFamily
                font.pixelSize: 13
                color: M3Theme.m3OnSurfaceVariant
                wrapMode: Text.WordWrap
            }

            // Edit Mode Button
            Rectangle {
                Layout.fillWidth: true
                height: 52
                radius: 26
                color: Service.SettingsService.barEditMode ? M3Theme.m3Primary : (editMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh)
                border.color: Service.SettingsService.barEditMode ? "transparent" : M3Theme.m3OutlineVariant
                border.width: 1

                Behavior on color {
                    ColorAnimation {
                        duration: 200
                    }
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 10

                    Text {
                        text: Service.SettingsService.barEditMode ? "check_circle" : "edit"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 22
                        color: Service.SettingsService.barEditMode ? M3Theme.m3OnPrimary : M3Theme.m3Primary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: Service.SettingsService.barEditMode ? "Exit Edit Mode" : "Enter Edit Mode"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 15
                        font.weight: Font.Medium
                        color: Service.SettingsService.barEditMode ? M3Theme.m3OnPrimary : M3Theme.m3Primary
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: editMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Service.SettingsService.setBarEditMode(!Service.SettingsService.barEditMode)
                }
            }

            // Divider
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: M3Theme.m3OutlineVariant
                opacity: 0.5
            }

            // Widget Sections - Clean Redesign
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 16

                Repeater {
                    model: [
                        { section: "left", title: "Left", icon: "dock_to_left", color: M3Theme.m3Primary },
                        { section: "center", title: "Center", icon: "view_column", color: M3Theme.m3Secondary },
                        { section: "right", title: "Right", icon: "dock_to_right", color: M3Theme.m3Tertiary }
                    ]

                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: sectionContent.implicitHeight + 24
                        radius: 14
                        color: M3Theme.m3SurfaceContainerHigh
                        border.width: 1
                        border.color: M3Theme.m3OutlineVariant
                        opacity: 0.8

                        property var widgets: {
                            switch (modelData.section) {
                            case "left": return Service.SettingsService.leftWidgets;
                            case "center": return Service.SettingsService.centerWidgets;
                            case "right": return Service.SettingsService.rightWidgets;
                            default: return [];
                            }
                        }

                        ColumnLayout {
                            id: sectionContent
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 10

                            // Section header
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Rectangle {
                                    width: 32
                                    height: 32
                                    radius: 8
                                    color: modelData.color
                                    opacity: 0.15

                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.icon
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 18
                                        color: modelData.color
                                    }
                                }

                                Column {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        text: modelData.title
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 13
                                        font.weight: Font.DemiBold
                                        color: M3Theme.m3OnSurface
                                    }

                                    Text {
                                        text: widgets.length === 0 ? "No widgets" : widgets.length + " widget" + (widgets.length !== 1 ? "s" : "")
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 10
                                        color: M3Theme.m3OnSurfaceVariant
                                    }
                                }

                                // Add button
                                Rectangle {
                                    width: 28
                                    height: 28
                                    radius: 14
                                    color: addBtnMA.containsMouse ? modelData.color : M3Theme.m3SurfaceContainerHighest
                                    opacity: addBtnMA.containsMouse ? 0.2 : 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: "add"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 18
                                        color: modelData.color
                                    }

                                    MouseArea {
                                        id: addBtnMA
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            addWidgetPopup.targetSection = modelData.section;
                                            addWidgetPopup.sectionColor = modelData.color;
                                            addWidgetPopup.open();
                                        }
                                    }
                                }
                            }

                            // Widget list
                            Flow {
                                Layout.fillWidth: true
                                spacing: 6
                                visible: widgets.length > 0

                                Repeater {
                                    model: widgets

                                    Rectangle {
                                        width: widgetChipContent.implicitWidth + 20
                                        height: 30
                                        radius: 8
                                        color: widgetChipMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainer

                                        property var widgetInfo: Service.SettingsService.getWidgetInfo(modelData)

                                        Row {
                                            id: widgetChipContent
                                            anchors.centerIn: parent
                                            spacing: 6

                                            Text {
                                                text: widgetInfo ? widgetInfo.icon : "widgets"
                                                font.family: "Material Symbols Outlined"
                                                font.pixelSize: 14
                                                color: M3Theme.m3OnSurfaceVariant
                                                anchors.verticalCenter: parent.verticalCenter
                                            }

                                            Text {
                                                text: widgetInfo ? widgetInfo.name : modelData
                                                font.family: M3Theme.fontFamily
                                                font.pixelSize: 11
                                                color: M3Theme.m3OnSurface
                                                anchors.verticalCenter: parent.verticalCenter
                                            }

                                            Text {
                                                text: "close"
                                                font.family: "Material Symbols Outlined"
                                                font.pixelSize: 14
                                                color: removeWidgetMA.containsMouse ? M3Theme.m3Error : M3Theme.m3OnSurfaceVariant
                                                anchors.verticalCenter: parent.verticalCenter
                                                opacity: widgetChipMA.containsMouse ? 1 : 0.5

                                                MouseArea {
                                                    id: removeWidgetMA
                                                    anchors.fill: parent
                                                    anchors.margins: -4
                                                    hoverEnabled: true
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: Service.SettingsService.removeWidget(modelData)
                                                }
                                            }
                                        }

                                        MouseArea {
                                            id: widgetChipMA
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            acceptedButtons: Qt.NoButton
                                        }
                                    }
                                }
                            }

                            // Empty state
                            Rectangle {
                                Layout.fillWidth: true
                                height: 36
                                radius: 8
                                color: "transparent"
                                border.width: 1
                                border.color: M3Theme.m3OutlineVariant
                                opacity: 0.5
                                visible: widgets.length === 0

                                Row {
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Text {
                                        text: "add"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 16
                                        color: M3Theme.m3OnSurfaceVariant
                                    }

                                    Text {
                                        text: "Click + to add widgets"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 11
                                        color: M3Theme.m3OnSurfaceVariant
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Reset Widgets Button
            Rectangle {
                Layout.fillWidth: true
                height: 44
                radius: 22
                color: resetWidgetsMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
                border.color: M3Theme.m3OutlineVariant
                border.width: 1

                Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: "restart_alt"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 18
                        color: M3Theme.m3OnSurfaceVariant
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Reset Widgets"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        color: M3Theme.m3OnSurfaceVariant
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: resetWidgetsMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Service.SettingsService.resetWidgetsToDefault()
                }
            }
        }
    }

    // ========================================
    // Reset All Bar Settings
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        height: 52
        radius: 16
        color: resetAllMA.containsMouse ? M3Theme.m3ErrorContainer : M3Theme.m3SurfaceContainer
        border.color: resetAllMA.containsMouse ? M3Theme.m3Error : M3Theme.m3OutlineVariant
        border.width: 1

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

        Row {
            anchors.centerIn: parent
            spacing: 10

            Text {
                text: "settings_backup_restore"
                font.family: "Material Symbols Outlined"
                font.pixelSize: 20
                color: resetAllMA.containsMouse ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurfaceVariant
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: "Reset All Bar Settings to Defaults"
                font.family: M3Theme.fontFamily
                font.pixelSize: 14
                color: resetAllMA.containsMouse ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurfaceVariant
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        MouseArea {
            id: resetAllMA
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                Service.SettingsService.setBarPosition("top");
                Service.SettingsService.setBarHeight(36);
                Service.SettingsService.setBarFloating(false);
                Service.SettingsService.setBarMargin(8);
                Service.SettingsService.setBarOpacity(1.0);
                Service.SettingsService.setBarShowBorder(true);
                Service.SettingsService.resetWidgetsToDefault();
            }
        }
    }

    // ========================================
    // Add Widget Popup - Simple & Clean
    // ========================================
    Popup {
        id: addWidgetPopup
        anchors.centerIn: Overlay.overlay
        width: 320
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        padding: 0

        property string targetSection: "left"
        property color sectionColor: M3Theme.m3Primary

        onClosed: {
            // Reset state when closed
            targetSection = "left";
            sectionColor = M3Theme.m3Primary;
        }

        background: Rectangle {
            color: M3Theme.m3SurfaceContainer
            radius: 20
            border.width: 1
            border.color: M3Theme.m3OutlineVariant
        }

        contentItem: ColumnLayout {
            spacing: 0

            // Header
            RowLayout {
                Layout.fillWidth: true
                Layout.margins: 16
                spacing: 12

                Text {
                    text: "widgets"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 24
                    color: addWidgetPopup.sectionColor
                }

                Text {
                    text: "Add Widget"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    color: M3Theme.m3OnSurface
                    Layout.fillWidth: true
                }

                Rectangle {
                    width: 32
                    height: 32
                    radius: 16
                    color: closeMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: closeMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: addWidgetPopup.close()
                    }
                }
            }

            // Divider
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: 16
                Layout.rightMargin: 16
                height: 1
                color: M3Theme.m3OutlineVariant
                opacity: 0.5
            }

            // Widget List
            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(400, widgetList.implicitHeight + 16)
                Layout.margins: 8
                contentHeight: widgetList.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: widgetList
                    width: parent.width
                    spacing: 4

                    Repeater {
                        model: Service.SettingsService.availableWidgets

                        Rectangle {
                            id: widgetItem
                            Layout.fillWidth: true
                            Layout.preferredHeight: 52
                            radius: 12

                            property bool isEnabled: Service.SettingsService.isWidgetEnabled(modelData.id)
                            property bool isHovered: widgetMA.containsMouse

                            color: {
                                if (isEnabled)
                                    return M3Theme.m3SurfaceContainerHigh;
                                if (isHovered)
                                    return M3Theme.m3SurfaceContainerHigh;
                                return "transparent";
                            }
                            opacity: isEnabled ? 0.5 : 1

                            Behavior on color {
                                ColorAnimation {
                                    duration: 100
                                }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 12

                                Rectangle {
                                    width: 36
                                    height: 36
                                    radius: 10
                                    color: M3Theme.m3SurfaceContainerHighest

                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.icon
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 20
                                        color: widgetItem.isHovered && !widgetItem.isEnabled ? M3Theme.m3Primary : M3Theme.m3OnSurfaceVariant
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        text: modelData.name
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 14
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnSurface
                                    }

                                    Text {
                                        text: modelData.description
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 11
                                        color: M3Theme.m3OnSurfaceVariant
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }

                                Text {
                                    text: widgetItem.isEnabled ? "check_circle" : "add"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 22
                                    color: widgetItem.isEnabled ? M3Theme.m3Primary : M3Theme.m3OnSurfaceVariant
                                }
                            }

                            MouseArea {
                                id: widgetMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: widgetItem.isEnabled ? Qt.ArrowCursor : Qt.PointingHandCursor
                                onClicked: {
                                    if (!widgetItem.isEnabled) {
                                        Service.SettingsService.addWidget(modelData.id, addWidgetPopup.targetSection);
                                        addWidgetPopup.close();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
