import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../ui" as UI

// ============================================================================
// ComponentsTestPopup - Test popup to preview all UI components
// ============================================================================

PanelWindow {
    id: testPopup

    property bool isOpen: false
    required property var screen

    visible: isOpen

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Ignore
    focusable: true
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "components-test"

    function open() {
        isOpen = true;
    }

    function close() {
        isOpen = false;
    }

    function toggle() {
        isOpen = !isOpen;
    }

    // Backdrop
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.6)
        opacity: testPopup.isOpen ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animMedium
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: testPopup.close()
        }
    }

    // Main container
    Rectangle {
        id: container
        anchors.centerIn: parent
        width: Math.min(parent.width - 80, 900)
        height: Math.min(parent.height - 80, 700)

        color: M3Theme.m3Surface
        radius: 28
        border.color: M3Theme.m3OutlineVariant
        border.width: 1

        opacity: testPopup.isOpen ? 1 : 0
        scale: testPopup.isOpen ? 1 : 0.9

        Behavior on opacity {
            NumberAnimation {
                duration: M3Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: M3Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }

        // Header
        Rectangle {
            id: header
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 64

            color: M3Theme.m3SurfaceContainer
            radius: 28

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 28
                color: parent.color
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 24
                anchors.rightMargin: 16
                spacing: 16

                Text {
                    text: "widgets"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 28
                    color: M3Theme.m3Primary
                }

                Text {
                    text: "UI Components Test"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 22
                    font.weight: Font.Medium
                    color: M3Theme.m3OnSurface
                    Layout.fillWidth: true
                }

                UI.IconButton {
                    icon: "close"
                    onClicked: testPopup.close()
                }
            }

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: M3Theme.m3OutlineVariant
                opacity: 0.5
            }
        }

        // Content
        Flickable {
            id: scrollView
            anchors.top: header.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 24

            contentWidth: width
            contentHeight: contentColumn.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: contentColumn
                width: parent.width
                spacing: 32

                // ==========================================
                // BUTTONS SECTION
                // ==========================================
                UI.Section {
                    Layout.fillWidth: true
                    title: "BUTTONS"
                    icon: "smart_button"

                    content: ColumnLayout {
                        spacing: 16

                        // Button variants
                        Text {
                            text: "Button Variants"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: 12

                            UI.Button {
                                text: "Filled"
                                variant: "filled"
                            }

                            UI.Button {
                                text: "Outlined"
                                variant: "outlined"
                            }

                            UI.Button {
                                text: "Text"
                                variant: "text"
                            }

                            UI.Button {
                                text: "Tonal"
                                variant: "tonal"
                            }

                            UI.Button {
                                text: "Elevated"
                                variant: "elevated"
                            }
                        }

                        // Buttons with icons
                        Text {
                            text: "Buttons with Icons"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                            Layout.topMargin: 8
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: 12

                            UI.Button {
                                text: "Add"
                                icon: "add"
                                variant: "filled"
                            }

                            UI.Button {
                                text: "Settings"
                                icon: "settings"
                                variant: "tonal"
                            }

                            UI.Button {
                                text: "Delete"
                                icon: "delete"
                                variant: "outlined"
                            }

                            UI.Button {
                                icon: "favorite"
                                variant: "filled"
                            }
                        }

                        // Icon Buttons
                        Text {
                            text: "Icon Buttons"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                            Layout.topMargin: 8
                        }

                        Row {
                            spacing: 8

                            UI.IconButton {
                                icon: "settings"
                                variant: "standard"
                            }

                            UI.IconButton {
                                icon: "favorite"
                                variant: "filled"
                            }

                            UI.IconButton {
                                icon: "bookmark"
                                variant: "tonal"
                            }

                            UI.IconButton {
                                icon: "share"
                                variant: "outlined"
                            }

                            UI.IconButton {
                                icon: "dark_mode"
                                variant: "standard"
                                toggleable: true
                            }
                        }

                        // FAB
                        Text {
                            text: "Floating Action Buttons"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                            Layout.topMargin: 8
                        }

                        Row {
                            spacing: 16

                            UI.FloatingActionButton {
                                icon: "add"
                                size: "small"
                            }

                            UI.FloatingActionButton {
                                icon: "edit"
                            }

                            UI.FloatingActionButton {
                                icon: "edit"
                                text: "Compose"
                                extended: true
                            }

                            UI.FloatingActionButton {
                                icon: "navigation"
                                size: "large"
                                variant: "tertiary"
                            }
                        }
                    }
                }

                // ==========================================
                // INPUT CONTROLS SECTION
                // ==========================================
                UI.Section {
                    Layout.fillWidth: true
                    title: "INPUT CONTROLS"
                    icon: "tune"

                    content: ColumnLayout {
                        spacing: 16

                        // Switches
                        Text {
                            text: "Switches"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        Row {
                            spacing: 24

                            UI.Switch {
                                checked: true
                            }

                            UI.Switch {
                                text: "With Label"
                                checked: false
                            }

                            UI.Switch {
                                text: "Checked"
                                checked: true
                                checkedIcon: "check"
                            }
                        }

                        // Checkboxes
                        Text {
                            text: "Checkboxes"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                            Layout.topMargin: 8
                        }

                        Row {
                            spacing: 16

                            UI.Checkbox {
                                checked: false
                            }

                            UI.Checkbox {
                                checked: true
                            }

                            UI.Checkbox {
                                text: "With Label"
                                checked: true
                            }

                            UI.Checkbox {
                                text: "Indeterminate"
                                indeterminate: true
                            }
                        }

                        // Sliders
                        Text {
                            text: "Sliders"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                            Layout.topMargin: 8
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 16

                            UI.Slider {
                                Layout.fillWidth: true
                                Layout.maximumWidth: 300
                                value: 30
                                from: 0
                                to: 100
                            }

                            UI.Slider {
                                Layout.fillWidth: true
                                Layout.maximumWidth: 300
                                value: 60
                                from: 0
                                to: 100
                                showValue: true
                            }
                        }

                        // Toggle Buttons
                        Text {
                            text: "Toggle Buttons"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                            Layout.topMargin: 8
                        }

                        Row {
                            spacing: 8

                            UI.ToggleButton {
                                text: "Option A"
                                toggled: true
                            }

                            UI.ToggleButton {
                                text: "Option B"
                                toggled: false
                            }

                            UI.ToggleButton {
                                icon: "format_bold"
                                toggled: true
                            }

                            UI.ToggleButton {
                                icon: "format_italic"
                                toggled: false
                            }
                        }
                    }
                }

                // ==========================================
                // TEXT INPUTS SECTION
                // ==========================================
                UI.Section {
                    Layout.fillWidth: true
                    title: "TEXT INPUTS"
                    icon: "edit"

                    content: ColumnLayout {
                        spacing: 16

                        Row {
                            spacing: 16

                            UI.TextField {
                                width: 250
                                label: "Username"
                                placeholder: "Enter username"
                                leadingIcon: "person"
                            }

                            UI.TextField {
                                width: 250
                                label: "Password"
                                placeholder: "Enter password"
                                leadingIcon: "lock"
                                password: true
                                variant: "outlined"
                            }
                        }

                        UI.SearchField {
                            Layout.fillWidth: true
                            Layout.maximumWidth: 400
                            placeholder: "Search components..."
                        }
                    }
                }

                // ==========================================
                // CHIPS SECTION
                // ==========================================
                UI.Section {
                    Layout.fillWidth: true
                    title: "CHIPS"
                    icon: "label"

                    content: ColumnLayout {
                        spacing: 16

                        Flow {
                            Layout.fillWidth: true
                            spacing: 8

                            UI.Chip {
                                text: "Assist"
                                icon: "calendar_today"
                                variant: "assist"
                            }

                            UI.Chip {
                                text: "Filter"
                                variant: "filter"
                                selected: true
                            }

                            UI.Chip {
                                text: "Filter Off"
                                variant: "filter"
                                selected: false
                            }

                            UI.Chip {
                                text: "Input"
                                variant: "input"
                                removable: true
                            }

                            UI.Chip {
                                text: "Suggestion"
                                variant: "suggestion"
                            }

                            UI.Chip {
                                text: "Elevated"
                                elevated: true
                            }
                        }
                    }
                }

                // ==========================================
                // PROGRESS INDICATORS SECTION
                // ==========================================
                UI.Section {
                    Layout.fillWidth: true
                    title: "PROGRESS INDICATORS"
                    icon: "hourglass_empty"

                    content: ColumnLayout {
                        spacing: 16

                        Text {
                            text: "Linear Progress"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        UI.ProgressBar {
                            Layout.fillWidth: true
                            Layout.maximumWidth: 300
                            value: 0.4
                        }

                        UI.ProgressBar {
                            Layout.fillWidth: true
                            Layout.maximumWidth: 300
                            indeterminate: true
                        }

                        Text {
                            text: "Circular Progress"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                            Layout.topMargin: 8
                        }

                        Row {
                            spacing: 24

                            UI.CircularProgress {
                                indeterminate: true
                                size: 32
                            }

                            UI.CircularProgress {
                                indeterminate: true
                                size: 48
                            }

                            UI.CircularProgress {
                                indeterminate: false
                                value: 0.7
                                size: 48
                                showTrack: true
                            }
                        }
                    }
                }

                // ==========================================
                // CARDS & BADGES SECTION
                // ==========================================
                UI.Section {
                    Layout.fillWidth: true
                    title: "CARDS, BADGES & AVATARS"
                    icon: "widgets"

                    content: ColumnLayout {
                        spacing: 16

                        Row {
                            spacing: 16

                            UI.Card {
                                width: 150
                                height: 100
                                variant: "elevated"

                                content: ColumnLayout {
                                    anchors.fill: parent
                                    spacing: 4

                                    Text {
                                        text: "Elevated"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 14
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnSurface
                                    }

                                    Text {
                                        text: "Card content"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 12
                                        color: M3Theme.m3OnSurfaceVariant
                                    }
                                }
                            }

                            UI.Card {
                                width: 150
                                height: 100
                                variant: "filled"

                                content: ColumnLayout {
                                    anchors.fill: parent
                                    spacing: 4

                                    Text {
                                        text: "Filled"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 14
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnSurface
                                    }

                                    Text {
                                        text: "Card content"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 12
                                        color: M3Theme.m3OnSurfaceVariant
                                    }
                                }
                            }

                            UI.Card {
                                width: 150
                                height: 100
                                variant: "outlined"

                                content: ColumnLayout {
                                    anchors.fill: parent
                                    spacing: 4

                                    Text {
                                        text: "Outlined"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 14
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnSurface
                                    }

                                    Text {
                                        text: "Card content"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 12
                                        color: M3Theme.m3OnSurfaceVariant
                                    }
                                }
                            }
                        }

                        Text {
                            text: "Badges"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                            Layout.topMargin: 8
                        }

                        Row {
                            spacing: 24

                            Item {
                                width: 48
                                height: 48

                                UI.IconButton {
                                    anchors.centerIn: parent
                                    icon: "notifications"
                                    variant: "standard"
                                }

                                UI.Badge {
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.topMargin: 4
                                    anchors.rightMargin: 4
                                }
                            }

                            Item {
                                width: 48
                                height: 48

                                UI.IconButton {
                                    anchors.centerIn: parent
                                    icon: "mail"
                                    variant: "standard"
                                }

                                UI.Badge {
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.topMargin: 2
                                    anchors.rightMargin: 2
                                    count: 5
                                }
                            }

                            Item {
                                width: 48
                                height: 48

                                UI.IconButton {
                                    anchors.centerIn: parent
                                    icon: "chat"
                                    variant: "standard"
                                }

                                UI.Badge {
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.topMargin: 2
                                    anchors.rightMargin: 2
                                    count: 128
                                    maxCount: 99
                                }
                            }
                        }

                        Text {
                            text: "Avatars"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurfaceVariant
                            Layout.topMargin: 8
                        }

                        Row {
                            spacing: 16

                            UI.Avatar {
                                size: 40
                                name: "John Doe"
                            }

                            UI.Avatar {
                                size: 48
                                name: "Alice Smith"
                                backgroundColor: M3Theme.m3TertiaryContainer
                                textColor: M3Theme.m3OnTertiaryContainer
                            }

                            UI.Avatar {
                                size: 56
                                icon: "person"
                            }

                            UI.Avatar {
                                size: 48
                                name: "Bob"
                                showStatus: true
                                online: true
                            }

                            UI.Avatar {
                                size: 48
                                name: "Carol"
                                showStatus: true
                                online: false
                            }
                        }
                    }
                }

                // ==========================================
                // LIST ITEMS SECTION
                // ==========================================
                UI.Section {
                    Layout.fillWidth: true
                    title: "LIST ITEMS"
                    icon: "list"

                    content: ColumnLayout {
                        spacing: 0

                        UI.ListItem {
                            Layout.fillWidth: true
                            title: "Simple List Item"
                            showDivider: true
                        }

                        UI.ListItem {
                            Layout.fillWidth: true
                            title: "With Leading Icon"
                            leadingIcon: "settings"
                            showDivider: true
                        }

                        UI.ListItem {
                            Layout.fillWidth: true
                            title: "Two Line Item"
                            subtitle: "Supporting text goes here"
                            leadingIcon: "person"
                            showDivider: true
                        }

                        UI.ListItem {
                            Layout.fillWidth: true
                            title: "With Trailing"
                            subtitle: "Has trailing icon"
                            leadingIcon: "folder"
                            trailingIcon: "chevron_right"
                            showDivider: true
                        }

                        UI.ListItem {
                            Layout.fillWidth: true
                            title: "With Avatar"
                            subtitle: "Using avatar style"
                            leadingIcon: "person"
                            leadingAvatar: true
                        }
                    }
                }

                // ==========================================
                // DIVIDERS SECTION
                // ==========================================
                UI.Section {
                    Layout.fillWidth: true
                    title: "DIVIDERS"
                    icon: "horizontal_rule"

                    content: ColumnLayout {
                        spacing: 16

                        Text {
                            text: "Full Width"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        UI.Divider {
                            Layout.fillWidth: true
                        }

                        Text {
                            text: "Inset"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        UI.Divider {
                            Layout.fillWidth: true
                            inset: true
                            insetAmount: 56
                        }

                        Text {
                            text: "Middle Inset"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        UI.Divider {
                            Layout.fillWidth: true
                            middleInset: true
                            insetAmount: 24
                        }
                    }
                }

                // Bottom spacing
                Item {
                    Layout.preferredHeight: 24
                }
            }
        }
    }
}
