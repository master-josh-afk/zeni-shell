import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import "../theme"
import "../../service" as Service

ColumnLayout {
    id: editor
    spacing: 16

    // ========================================
    // Bar Settings
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: barSettingsColumn.implicitHeight + 32
        radius: 20
        color: M3Theme.m3SurfaceContainerHigh

        ColumnLayout {
            id: barSettingsColumn
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            Text {
                text: "BAR SETTINGS"
                font.family: M3Theme.fontFamily
                font.pixelSize: 11
                font.weight: Font.Bold
                font.letterSpacing: 1
                color: M3Theme.m3Primary
            }

            // Bar Position
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Position"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                    Layout.preferredWidth: 80
                }

                Row {
                    spacing: 8

                    Repeater {
                        model: [
                            { value: "top", label: "Top", icon: "vertical_align_top" },
                            { value: "bottom", label: "Bottom", icon: "vertical_align_bottom" }
                        ]

                        Rectangle {
                            width: 80
                            height: 36
                            radius: 18
                            color: Service.SettingsService.barPosition === modelData.value ? M3Theme.m3PrimaryContainer : (posMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainer)
                            border.color: Service.SettingsService.barPosition === modelData.value ? M3Theme.m3Primary : "transparent"
                            border.width: 1

                            Row {
                                anchors.centerIn: parent
                                spacing: 4

                                Text {
                                    text: modelData.icon
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 16
                                    color: Service.SettingsService.barPosition === modelData.value ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    text: modelData.label
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: Service.SettingsService.barPosition === modelData.value ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            MouseArea {
                                id: posMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Service.SettingsService.setBarPosition(modelData.value)
                            }
                        }
                    }
                }
            }

            // Bar Height
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Height"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                    Layout.preferredWidth: 80
                }

                Slider {
                    id: heightSlider
                    Layout.fillWidth: true
                    from: 28
                    to: 56
                    stepSize: 2
                    value: Service.SettingsService.barHeight
                    onMoved: Service.SettingsService.setBarHeight(value)

                    background: Rectangle {
                        x: heightSlider.leftPadding
                        y: heightSlider.topPadding + heightSlider.availableHeight / 2 - height / 2
                        implicitWidth: 200
                        implicitHeight: 4
                        width: heightSlider.availableWidth
                        height: 4
                        radius: 2
                        color: M3Theme.m3SurfaceContainerHighest

                        Rectangle {
                            width: heightSlider.visualPosition * parent.width
                            height: parent.height
                            color: M3Theme.m3Primary
                            radius: 2
                        }
                    }

                    handle: Rectangle {
                        x: heightSlider.leftPadding + heightSlider.visualPosition * (heightSlider.availableWidth - width)
                        y: heightSlider.topPadding + heightSlider.availableHeight / 2 - height / 2
                        implicitWidth: 20
                        implicitHeight: 20
                        radius: 10
                        color: M3Theme.m3Primary
                        border.color: M3Theme.m3OnPrimary
                        border.width: 2
                    }
                }

                Text {
                    text: Service.SettingsService.barHeight + "px"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 12
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.preferredWidth: 40
                }
            }

            // Floating Toggle
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Floating"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                    Layout.fillWidth: true
                }

                Switch {
                    checked: Service.SettingsService.barFloating
                    onToggled: Service.SettingsService.setBarFloating(checked)
                }
            }

            // Bar Margin (only when floating)
            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                visible: Service.SettingsService.barFloating

                Text {
                    text: "Margin"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                    Layout.preferredWidth: 80
                }

                Slider {
                    id: marginSlider
                    Layout.fillWidth: true
                    from: 4
                    to: 24
                    stepSize: 2
                    value: Service.SettingsService.barMargin
                    onMoved: Service.SettingsService.setBarMargin(value)

                    background: Rectangle {
                        x: marginSlider.leftPadding
                        y: marginSlider.topPadding + marginSlider.availableHeight / 2 - height / 2
                        implicitWidth: 200
                        implicitHeight: 4
                        width: marginSlider.availableWidth
                        height: 4
                        radius: 2
                        color: M3Theme.m3SurfaceContainerHighest

                        Rectangle {
                            width: marginSlider.visualPosition * parent.width
                            height: parent.height
                            color: M3Theme.m3Primary
                            radius: 2
                        }
                    }

                    handle: Rectangle {
                        x: marginSlider.leftPadding + marginSlider.visualPosition * (marginSlider.availableWidth - width)
                        y: marginSlider.topPadding + marginSlider.availableHeight / 2 - height / 2
                        implicitWidth: 20
                        implicitHeight: 20
                        radius: 10
                        color: M3Theme.m3Primary
                        border.color: M3Theme.m3OnPrimary
                        border.width: 2
                    }
                }

                Text {
                    text: Service.SettingsService.barMargin + "px"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 12
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.preferredWidth: 40
                }
            }

            // Opacity Slider
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Opacity"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                    Layout.preferredWidth: 80
                }

                Slider {
                    id: opacitySlider
                    Layout.fillWidth: true
                    from: 0
                    to: 1.0
                    stepSize: 0.05
                    value: Service.SettingsService.barOpacity
                    onMoved: Service.SettingsService.setBarOpacity(value)

                    background: Rectangle {
                        x: opacitySlider.leftPadding
                        y: opacitySlider.topPadding + opacitySlider.availableHeight / 2 - height / 2
                        implicitWidth: 200
                        implicitHeight: 4
                        width: opacitySlider.availableWidth
                        height: 4
                        radius: 2
                        color: M3Theme.m3SurfaceContainerHighest

                        Rectangle {
                            width: opacitySlider.visualPosition * parent.width
                            height: parent.height
                            color: M3Theme.m3Primary
                            radius: 2
                        }
                    }

                    handle: Rectangle {
                        x: opacitySlider.leftPadding + opacitySlider.visualPosition * (opacitySlider.availableWidth - width)
                        y: opacitySlider.topPadding + opacitySlider.availableHeight / 2 - height / 2
                        implicitWidth: 20
                        implicitHeight: 20
                        radius: 10
                        color: M3Theme.m3Primary
                        border.color: M3Theme.m3OnPrimary
                        border.width: 2
                    }
                }

                Text {
                    text: Math.round(Service.SettingsService.barOpacity * 100) + "%"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 12
                    color: M3Theme.m3OnSurfaceVariant
                    Layout.preferredWidth: 40
                }
            }

            // Show Border Toggle
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Show Border"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurface
                    Layout.fillWidth: true
                }

                Switch {
                    checked: Service.SettingsService.barShowBorder
                    onToggled: Service.SettingsService.setBarShowBorder(checked)
                }
            }

            // Edit Mode Button
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                radius: 22
                color: editModeMA.containsMouse ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainer
                border.color: M3Theme.m3Primary
                border.width: 1

                Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: "edit"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3Primary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Enter Widget Edit Mode"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        color: M3Theme.m3Primary
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: editModeMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Service.SettingsService.setBarEditMode(true)
                }
            }
        }
    }

    // ========================================
    // Bar Preview
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 100
        radius: 20
        color: M3Theme.m3SurfaceContainerHigh

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 8

            Text {
                text: "PREVIEW"
                font.family: M3Theme.fontFamily
                font.pixelSize: 11
                font.weight: Font.Bold
                font.letterSpacing: 1
                color: M3Theme.m3Primary
            }

            // Mini bar preview
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                radius: Service.SettingsService.barStyle === "pill" ? 18 : (Service.SettingsService.barStyle === "islands" ? 12 : 0)
                color: M3Theme.m3SurfaceContainer
                border.color: M3Theme.m3OutlineVariant
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 8

                    // Left widgets preview
                    Row {
                        spacing: 4
                        Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter

                        Repeater {
                            model: Service.SettingsService.leftWidgets

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: M3Theme.m3PrimaryContainer

                                Text {
                                    anchors.centerIn: parent
                                    text: {
                                        var info = Service.SettingsService.getWidgetInfo(modelData);
                                        return info ? info.icon : "widgets";
                                    }
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 14
                                    color: M3Theme.m3OnPrimaryContainer
                                }
                            }
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    // Center widgets preview
                    Row {
                        spacing: 4
                        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter

                        Repeater {
                            model: Service.SettingsService.centerWidgets

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: M3Theme.m3SecondaryContainer

                                Text {
                                    anchors.centerIn: parent
                                    text: {
                                        var info = Service.SettingsService.getWidgetInfo(modelData);
                                        return info ? info.icon : "widgets";
                                    }
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 14
                                    color: M3Theme.m3OnSecondaryContainer
                                }
                            }
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    // Right widgets preview
                    Row {
                        spacing: 4
                        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

                        Repeater {
                            model: Service.SettingsService.rightWidgets

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 12
                                color: M3Theme.m3TertiaryContainer

                                Text {
                                    anchors.centerIn: parent
                                    text: {
                                        var info = Service.SettingsService.getWidgetInfo(modelData);
                                        return info ? info.icon : "widgets";
                                    }
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 14
                                    color: M3Theme.m3OnTertiaryContainer
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ========================================
    // Widget Sections
    // ========================================
    Repeater {
        model: [
            {
                section: "left",
                title: "LEFT SECTION",
                color: M3Theme.m3PrimaryContainer,
                textColor: M3Theme.m3OnPrimaryContainer
            },
            {
                section: "center",
                title: "CENTER SECTION",
                color: M3Theme.m3SecondaryContainer,
                textColor: M3Theme.m3OnSecondaryContainer
            },
            {
                section: "right",
                title: "RIGHT SECTION",
                color: M3Theme.m3TertiaryContainer,
                textColor: M3Theme.m3OnTertiaryContainer
            }
        ]

        delegate: Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: sectionColumn.implicitHeight + 32
            radius: 20
            color: M3Theme.m3SurfaceContainerHigh

            required property var modelData
            required property int index

            ColumnLayout {
                id: sectionColumn
                anchors.fill: parent
                anchors.margins: 16
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: modelData.color
                    }

                    Text {
                        text: modelData.title
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        font.letterSpacing: 1
                        color: M3Theme.m3Primary
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    // Add widget button
                    Rectangle {
                        width: 28
                        height: 28
                        radius: 14
                        color: addBtnMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "add"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: M3Theme.m3Primary
                        }

                        MouseArea {
                            id: addBtnMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                addWidgetPopup.targetSection = modelData.section;
                                addWidgetPopup.open();
                            }
                        }
                    }
                }

                // Widget list
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    property var widgets: {
                        switch (modelData.section) {
                        case "left":
                            return Service.SettingsService.leftWidgets;
                        case "center":
                            return Service.SettingsService.centerWidgets;
                        case "right":
                            return Service.SettingsService.rightWidgets;
                        default:
                            return [];
                        }
                    }

                    Repeater {
                        model: parent.widgets

                        delegate: Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 52
                            radius: 12
                            color: widgetItemMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainer

                            required property string modelData
                            required property int index

                            property var widgetInfo: Service.SettingsService.getWidgetInfo(modelData)

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 8
                                spacing: 12

                                // Drag handle
                                Text {
                                    Layout.alignment: Qt.AlignVCenter
                                    text: "drag_indicator"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 20
                                    color: M3Theme.m3OnSurfaceVariant
                                    opacity: 0.5
                                }

                                // Widget icon
                                Rectangle {
                                    Layout.alignment: Qt.AlignVCenter
                                    width: 36
                                    height: 36
                                    radius: 18
                                    color: sectionColumn.parent.modelData.color

                                    Text {
                                        anchors.centerIn: parent
                                        text: widgetInfo ? widgetInfo.icon : "widgets"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 18
                                        color: sectionColumn.parent.modelData.textColor
                                    }
                                }

                                // Widget info
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter
                                    spacing: 2

                                    Text {
                                        text: widgetInfo ? widgetInfo.name : modelData
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 14
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnSurface
                                    }

                                    Text {
                                        text: widgetInfo ? widgetInfo.description : ""
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 12
                                        color: M3Theme.m3OnSurfaceVariant
                                    }
                                }

                                // Move up button
                                Rectangle {
                                    Layout.alignment: Qt.AlignVCenter
                                    width: 32
                                    height: 32
                                    radius: 16
                                    color: moveUpMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"
                                    visible: index > 0

                                    Text {
                                        anchors.centerIn: parent
                                        text: "expand_less"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 20
                                        color: M3Theme.m3OnSurfaceVariant
                                    }

                                    MouseArea {
                                        id: moveUpMA
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Service.SettingsService.moveWidgetUp(modelData)
                                    }
                                }

                                // Move down button
                                Rectangle {
                                    Layout.alignment: Qt.AlignVCenter
                                    width: 32
                                    height: 32
                                    radius: 16
                                    color: moveDownMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                                    property var currentList: {
                                        switch (sectionColumn.parent.modelData.section) {
                                        case "left":
                                            return Service.SettingsService.leftWidgets;
                                        case "center":
                                            return Service.SettingsService.centerWidgets;
                                        case "right":
                                            return Service.SettingsService.rightWidgets;
                                        default:
                                            return [];
                                        }
                                    }
                                    visible: index < currentList.length - 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: "expand_more"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 20
                                        color: M3Theme.m3OnSurfaceVariant
                                    }

                                    MouseArea {
                                        id: moveDownMA
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Service.SettingsService.moveWidgetDown(modelData)
                                    }
                                }

                                // Remove button
                                Rectangle {
                                    Layout.alignment: Qt.AlignVCenter
                                    width: 32
                                    height: 32
                                    radius: 16
                                    color: removeMA.containsMouse ? M3Theme.m3ErrorContainer : "transparent"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "close"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 18
                                        color: removeMA.containsMouse ? M3Theme.m3OnErrorContainer : M3Theme.m3OnSurfaceVariant
                                    }

                                    MouseArea {
                                        id: removeMA
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Service.SettingsService.removeWidget(modelData)
                                    }
                                }
                            }

                            MouseArea {
                                id: widgetItemMA
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.NoButton
                            }
                        }
                    }

                    // Empty state
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 52
                        radius: 12
                        color: M3Theme.m3SurfaceContainer
                        visible: parent.widgets.length === 0

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 8

                            Text {
                                text: "add_circle_outline"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 20
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: 0.5
                            }

                            Text {
                                text: "No widgets - click + to add"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 13
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: 0.7
                            }
                        }
                    }
                }
            }
        }
    }

    // ========================================
    // Reset Button
    // ========================================
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 52
        radius: 16
        color: resetMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh

        RowLayout {
            anchors.centerIn: parent
            spacing: 8

            Text {
                text: "restart_alt"
                font.family: "Material Symbols Outlined"
                font.pixelSize: 20
                color: M3Theme.m3Primary
            }

            Text {
                text: "Reset to Default Layout"
                font.family: M3Theme.fontFamily
                font.pixelSize: 14
                font.weight: Font.Medium
                color: M3Theme.m3OnSurface
            }
        }

        MouseArea {
            id: resetMA
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Service.SettingsService.resetWidgetsToDefault()
        }
    }

    // ========================================
    // Add Widget Popup
    // ========================================
    Popup {
        id: addWidgetPopup
        parent: Overlay.overlay
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        width: 320
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        property string targetSection: "left"

        background: Rectangle {
            color: M3Theme.m3Surface
            radius: 28
            border.color: M3Theme.m3OutlineVariant
            border.width: 1

            // Shadow
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 4
                radius: parent.radius
                color: Qt.rgba(0, 0, 0, 0.2)
                z: -1
            }
        }

        contentItem: ColumnLayout {
            spacing: 16

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Rectangle {
                    width: 40
                    height: 40
                    radius: 12
                    color: M3Theme.m3PrimaryContainer

                    Text {
                        anchors.centerIn: parent
                        text: "widgets"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 22
                        color: M3Theme.m3OnPrimaryContainer
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "Add Widget"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 18
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                    }

                    Text {
                        text: {
                            switch (addWidgetPopup.targetSection) {
                            case "left":
                                return "to left section";
                            case "center":
                                return "to center section";
                            case "right":
                                return "to right section";
                            default:
                                return "";
                            }
                        }
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }

                // Close button
                Rectangle {
                    width: 32
                    height: 32
                    radius: 16
                    color: closePopupMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: closePopupMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: addWidgetPopup.close()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: M3Theme.m3OutlineVariant
                opacity: 0.5
            }

            // Available widgets
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Repeater {
                    model: Service.SettingsService.availableWidgets

                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 56
                        radius: 12
                        color: {
                            if (isEnabled)
                                return M3Theme.m3SurfaceContainerHighest;
                            return availableMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent";
                        }
                        opacity: isEnabled ? 0.5 : 1

                        required property var modelData
                        required property int index

                        property bool isEnabled: Service.SettingsService.isWidgetEnabled(modelData.id)

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 12

                            Rectangle {
                                Layout.alignment: Qt.AlignVCenter
                                width: 40
                                height: 40
                                radius: 20
                                color: M3Theme.m3SurfaceContainerHighest

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.icon
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 20
                                    color: M3Theme.m3OnSurfaceVariant
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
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
                                    font.pixelSize: 12
                                    color: M3Theme.m3OnSurfaceVariant
                                }
                            }

                            Text {
                                Layout.alignment: Qt.AlignVCenter
                                text: isEnabled ? "check_circle" : "add_circle_outline"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 24
                                color: isEnabled ? M3Theme.m3Primary : M3Theme.m3OnSurfaceVariant
                            }
                        }

                        MouseArea {
                            id: availableMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: isEnabled ? Qt.ArrowCursor : Qt.PointingHandCursor
                            onClicked: {
                                if (!isEnabled) {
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
