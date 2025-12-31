import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import "../../theme"
import "../../../service" as Service

// Zenith Welcome Dialog - Developer-focused setup wizard
PanelWindow {
    id: welcomeDialog

    property bool isOpen: false
    required property var screen
    property int currentStep: 0
    property int totalSteps: 5
    
    // User selections
    property int selectedThemeIndex: 0
    property int selectedModeIndex: 1  // 0=Light, 1=Dark, 2=Auto
    property int selectedBarStyle: 1   // 0=Full, 1=Pill, 2=Islands
    property string userName: Quickshell.env("USER") || ""
    
    // Theme data
    property var themeOptions: [
        { id: "ocean", name: "Ocean", color: "#82D8FF" },
        { id: "mint", name: "Mint", color: "#6EE7B7" },
        { id: "sunset", name: "Sunset", color: "#FBBF24" },
        { id: "lavender", name: "Lavender", color: "#C4B5FD" },
        { id: "rose", name: "Rose", color: "#FDA4AF" },
        { id: "dynamic", name: "Dynamic", color: M3Theme.m3Primary, isDynamic: true }
    ]

    visible: isOpen

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    function open() {
        currentStep = 0;
        isOpen = true;
    }

    function close() {
        isOpen = false;
    }

    function nextStep() {
        if (currentStep < totalSteps - 1) {
            currentStep++;
        } else {
            close();
        }
    }

    function prevStep() {
        if (currentStep > 0) {
            currentStep--;
        }
    }

    // Background overlay
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: welcomeDialog.isOpen ? 0.85 : 0

        Behavior on opacity {
            NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
        }
    }

    // Main Dialog Card
    Rectangle {
        id: dialogCard
        anchors.centerIn: parent
        width: Math.min(parent.width - 100, 780)
        height: Math.min(parent.height - 80, 560)
        radius: 24
        color: M3Theme.m3Surface

        scale: welcomeDialog.isOpen ? 1 : 0.92
        opacity: welcomeDialog.isOpen ? 1 : 0

        Behavior on scale {
            NumberAnimation { duration: 350; easing.type: Easing.OutBack; easing.overshoot: 1.05 }
        }

        Behavior on opacity {
            NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
        }

        // Prevent clicks from going through to background
        MouseArea {
            anchors.fill: parent
            // Just consume clicks, don't do anything
        }

        // Border
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            radius: parent.radius
            border.color: M3Theme.m3OutlineVariant
            border.width: 1
            opacity: 0.5
        }

        RowLayout {
            anchors.fill: parent
            spacing: 0

            // ========================================
            // Left Panel - Branding & Visual
            // ========================================
            Rectangle {
                id: leftPanel
                Layout.preferredWidth: 280
                Layout.fillHeight: true
                radius: 24
                color: M3Theme.m3SurfaceContainerHigh

                // Subtle gradient accent at top
                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 120
                    radius: 24
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Qt.rgba(M3Theme.m3Primary.r, M3Theme.m3Primary.g, M3Theme.m3Primary.b, 0.12) }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }

                // Cover right corners to blend with right panel
                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 24
                    color: M3Theme.m3SurfaceContainerHigh
                }

                // Main content
                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 24

                    // Animated Logo Container
                    Rectangle {
                        id: logoContainer
                        Layout.alignment: Qt.AlignHCenter
                        width: 88
                        height: 88
                        radius: 24
                        color: M3Theme.m3PrimaryContainer
                        
                        // Subtle glow ring (only animates when dialog opens)
                        Rectangle {
                            id: glowRing
                            anchors.centerIn: parent
                            width: parent.width + 16
                            height: parent.height + 16
                            radius: 28
                            color: "transparent"
                            border.color: M3Theme.m3Primary
                            border.width: 2
                            opacity: 0
                            scale: 0.9
                            
                            // One-time pulse animation on open
                            SequentialAnimation {
                                id: pulseAnim
                                running: welcomeDialog.isOpen
                                loops: 1
                                
                                ParallelAnimation {
                                    NumberAnimation { target: glowRing; property: "opacity"; from: 0; to: 0.6; duration: 400; easing.type: Easing.OutCubic }
                                    NumberAnimation { target: glowRing; property: "scale"; from: 0.9; to: 1.0; duration: 400; easing.type: Easing.OutCubic }
                                }
                                ParallelAnimation {
                                    NumberAnimation { target: glowRing; property: "opacity"; to: 0; duration: 600; easing.type: Easing.InCubic }
                                    NumberAnimation { target: glowRing; property: "scale"; to: 1.1; duration: 600; easing.type: Easing.InCubic }
                                }
                            }
                        }

                        Text {
                            id: logoIcon
                            anchors.centerIn: parent
                            text: "terminal"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 44
                            color: M3Theme.m3OnPrimaryContainer
                            
                            // Subtle scale on step change
                            scale: 1.0
                            Behavior on scale {
                                NumberAnimation { duration: 200; easing.type: Easing.OutBack }
                            }
                        }
                        
                        // Trigger icon bounce on step change
                        Connections {
                            target: welcomeDialog
                            function onCurrentStepChanged() {
                                logoIcon.scale = 0.85;
                                logoIcon.scale = 1.0;
                            }
                        }
                    }

                    // Brand Text
                    ColumnLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 6

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "ZENITH"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 32
                            font.weight: Font.Bold
                            font.letterSpacing: 5
                            color: M3Theme.m3OnSurface
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "Developer Shell"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 13
                            color: M3Theme.m3OnSurfaceVariant
                            font.letterSpacing: 0.5
                        }
                    }

                    // Version + Status Row
                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 8

                        Rectangle {
                            width: versionText.width + 16
                            height: 26
                            radius: 13
                            color: M3Theme.m3SurfaceContainerHighest

                            Text {
                                id: versionText
                                anchors.centerIn: parent
                                text: "v1.0.0"
                                font.family: "JetBrains Mono, monospace"
                                font.pixelSize: 11
                                color: M3Theme.m3OnSurfaceVariant
                            }
                        }

                        Rectangle {
                            width: stableRow.width + 12
                            height: 26
                            radius: 13
                            color: M3Theme.m3TertiaryContainer

                            Row {
                                id: stableRow
                                anchors.centerIn: parent
                                spacing: 4

                                Text {
                                    text: "check"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 12
                                    color: M3Theme.m3OnTertiaryContainer
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    text: "Stable"
                                    font.family: M3Theme.fontFamily
                                    font.pixelSize: 10
                                    font.weight: Font.Medium
                                    color: M3Theme.m3OnTertiaryContainer
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                        }
                    }
                }

                // Step indicator - bottom
                Row {
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottomMargin: 28
                    spacing: 8

                    Repeater {
                        model: welcomeDialog.totalSteps

                        Rectangle {
                            width: 6
                            height: 6
                            radius: 3
                            color: index <= welcomeDialog.currentStep ? M3Theme.m3Primary : M3Theme.m3OutlineVariant
                            opacity: index === welcomeDialog.currentStep ? 1.0 : (index < welcomeDialog.currentStep ? 0.7 : 0.4)
                            
                            scale: index === welcomeDialog.currentStep ? 1.3 : 1.0

                            Behavior on scale {
                                NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                            }

                            Behavior on color {
                                ColorAnimation { duration: 200 }
                            }
                            
                            Behavior on opacity {
                                NumberAnimation { duration: 200 }
                            }
                        }
                    }
                }

                // Step label
                Text {
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottomMargin: 48
                    text: "Step " + (welcomeDialog.currentStep + 1) + " of " + welcomeDialog.totalSteps
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 11
                    color: M3Theme.m3OnSurfaceVariant
                    opacity: 0.7
                }
            }

            // ========================================
            // Right Panel - Content
            // ========================================
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 32
                    spacing: 0

                    // Content Stack
                    StackLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        currentIndex: welcomeDialog.currentStep

                        // ========================================
                        // Step 0: Welcome
                        // ========================================
                        ColumnLayout {
                            spacing: 0

                            Item { Layout.fillHeight: true }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 16

                                Text {
                                    text: "Welcome, Developer"
                                    font.family: "Google Sans"
                                    font.pixelSize: 28
                                    font.weight: Font.Medium
                                    color: M3Theme.m3OnSurface
                                }

                                Text {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: parent.width
                                    text: "Zenith is a modern, customizable shell built for developers who demand efficiency and aesthetics. Let's configure your workspace."
                                    font.family: "Google Sans"
                                    font.pixelSize: 15
                                    color: M3Theme.m3OnSurfaceVariant
                                    wrapMode: Text.WordWrap
                                    lineHeight: 1.5
                                }
                            }

                            Item { Layout.preferredHeight: 32 }

                            // Feature cards
                            GridLayout {
                                Layout.fillWidth: true
                                columns: 2
                                rowSpacing: 12
                                columnSpacing: 12

                                Repeater {
                                    model: [
                                        { icon: "code", title: "Developer First", desc: "Built with devs in mind" },
                                        { icon: "speed", title: "Blazing Fast", desc: "Minimal resource usage" },
                                        { icon: "tune", title: "Fully Customizable", desc: "Every pixel is yours" },
                                        { icon: "terminal", title: "IPC Commands", desc: "Script everything" }
                                    ]

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 72
                                        radius: 16
                                        color: M3Theme.m3SurfaceContainerHigh

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 14
                                            spacing: 14

                                            Rectangle {
                                                width: 44
                                                height: 44
                                                radius: 12
                                                color: M3Theme.m3PrimaryContainer

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: modelData.icon
                                                    font.family: "Material Symbols Outlined"
                                                    font.pixelSize: 22
                                                    color: M3Theme.m3OnPrimaryContainer
                                                }
                                            }

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 2

                                                Text {
                                                    text: modelData.title
                                                    font.family: "Google Sans"
                                                    font.pixelSize: 14
                                                    font.weight: Font.Medium
                                                    color: M3Theme.m3OnSurface
                                                }

                                                Text {
                                                    text: modelData.desc
                                                    font.family: "Google Sans"
                                                    font.pixelSize: 12
                                                    color: M3Theme.m3OnSurfaceVariant
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }
                        }

                        // ========================================
                        // Step 1: Profile Setup
                        // ========================================
                        ColumnLayout {
                            spacing: 0

                            Text {
                                text: "Set Up Your Profile"
                                font.family: "Google Sans"
                                font.pixelSize: 24
                                font.weight: Font.Medium
                                color: M3Theme.m3OnSurface
                            }

                            Text {
                                Layout.topMargin: 8
                                text: "This name will appear in your dashboard and notifications."
                                font.family: "Google Sans"
                                font.pixelSize: 14
                                color: M3Theme.m3OnSurfaceVariant
                            }

                            Item { Layout.preferredHeight: 32 }

                            // Avatar + Name row
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 24

                                // Avatar
                                Rectangle {
                                    width: 96
                                    height: 96
                                    radius: 24
                                    color: M3Theme.m3PrimaryContainer

                                    Text {
                                        anchors.centerIn: parent
                                        text: "person"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 48
                                        color: M3Theme.m3OnPrimaryContainer
                                    }

                                    // Edit badge
                                    Rectangle {
                                        anchors.right: parent.right
                                        anchors.bottom: parent.bottom
                                        anchors.margins: -4
                                        width: 32
                                        height: 32
                                        radius: 16
                                        color: M3Theme.m3Primary

                                        Text {
                                            anchors.centerIn: parent
                                            text: "edit"
                                            font.family: "Material Symbols Outlined"
                                            font.pixelSize: 16
                                            color: M3Theme.m3OnPrimary
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                        }
                                    }
                                }

                                // Name input
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Text {
                                        text: "Display Name"
                                        font.family: "Google Sans"
                                        font.pixelSize: 12
                                        font.weight: Font.Medium
                                        color: M3Theme.m3OnSurfaceVariant
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 52
                                        radius: 12
                                        color: M3Theme.m3SurfaceContainerHigh
                                        border.color: profileNameInput.activeFocus ? M3Theme.m3Primary : "transparent"
                                        border.width: 2

                                        TextInput {
                                            id: profileNameInput
                                            anchors.fill: parent
                                            anchors.leftMargin: 16
                                            anchors.rightMargin: 16
                                            verticalAlignment: Text.AlignVCenter
                                            font.family: "Google Sans"
                                            font.pixelSize: 16
                                            color: M3Theme.m3OnSurface
                                            text: Quickshell.env("USER") || ""
                                            selectByMouse: true

                                            Text {
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: "Enter your name..."
                                                font.family: "Google Sans"
                                                font.pixelSize: 16
                                                color: M3Theme.m3OnSurfaceVariant
                                                opacity: 0.5
                                                visible: !parent.text && !parent.activeFocus
                                            }
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }

                            // Tip card
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 56
                                radius: 12
                                color: M3Theme.m3TertiaryContainer

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 16
                                    spacing: 12

                                    Text {
                                        text: "info"
                                        font.family: "Material Symbols Outlined"
                                        font.pixelSize: 20
                                        color: M3Theme.m3OnTertiaryContainer
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: "Pro tip: You can change this anytime via Settings or IPC"
                                        font.family: "Google Sans"
                                        font.pixelSize: 13
                                        color: M3Theme.m3OnTertiaryContainer
                                    }
                                }
                            }
                        }

                        // ========================================
                        // Step 2: Theme Selection
                        // ========================================
                        ColumnLayout {
                            spacing: 0

                            Text {
                                text: "Choose Your Theme"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 24
                                font.weight: Font.Medium
                                color: M3Theme.m3OnSurface
                            }

                            Text {
                                Layout.topMargin: 8
                                text: "Pick a color scheme that suits your workflow."
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 14
                                color: M3Theme.m3OnSurfaceVariant
                            }

                            Item { Layout.preferredHeight: 24 }

                            // Theme grid
                            GridLayout {
                                Layout.fillWidth: true
                                columns: 3
                                rowSpacing: 12
                                columnSpacing: 12

                                Repeater {
                                    model: welcomeDialog.themeOptions

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 80
                                        radius: 16
                                        color: themeItemMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh
                                        border.color: index === welcomeDialog.selectedThemeIndex ? M3Theme.m3Primary : "transparent"
                                        border.width: 2
                                        
                                        Behavior on color { ColorAnimation { duration: 150 } }
                                        Behavior on border.color { ColorAnimation { duration: 150 } }

                                        ColumnLayout {
                                            anchors.centerIn: parent
                                            spacing: 8

                                            Rectangle {
                                                Layout.alignment: Qt.AlignHCenter
                                                width: 36
                                                height: 36
                                                radius: 18
                                                color: modelData.color

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: modelData.isDynamic ? "auto_awesome" : (index === welcomeDialog.selectedThemeIndex ? "check" : "")
                                                    font.family: "Material Symbols Outlined"
                                                    font.pixelSize: 18
                                                    color: "#FFFFFF"
                                                }
                                            }

                                            Text {
                                                Layout.alignment: Qt.AlignHCenter
                                                text: modelData.name
                                                font.family: M3Theme.fontFamily
                                                font.pixelSize: 12
                                                font.weight: Font.Medium
                                                color: M3Theme.m3OnSurface
                                            }
                                        }

                                        MouseArea {
                                            id: themeItemMA
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                welcomeDialog.selectedThemeIndex = index;
                                                M3Theme.setTheme(modelData.id);
                                            }
                                        }
                                    }
                                }
                            }

                            Item { Layout.preferredHeight: 20 }

                            // Mode selector
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 48
                                radius: 24
                                color: M3Theme.m3SurfaceContainerHigh

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    spacing: 4

                                    Repeater {
                                        model: [
                                            { icon: "light_mode", label: "Light" },
                                            { icon: "dark_mode", label: "Dark" },
                                            { icon: "routine", label: "Auto" }
                                        ]

                                        Rectangle {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            radius: 20
                                            color: index === welcomeDialog.selectedModeIndex ? M3Theme.m3Primary : (modeItemMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent")
                                            
                                            Behavior on color { ColorAnimation { duration: 150 } }

                                            RowLayout {
                                                anchors.centerIn: parent
                                                spacing: 6

                                                Text {
                                                    text: modelData.icon
                                                    font.family: "Material Symbols Outlined"
                                                    font.pixelSize: 16
                                                    color: index === welcomeDialog.selectedModeIndex ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                                                }

                                                Text {
                                                    text: modelData.label
                                                    font.family: M3Theme.fontFamily
                                                    font.pixelSize: 13
                                                    font.weight: Font.Medium
                                                    color: index === welcomeDialog.selectedModeIndex ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                                                }
                                            }

                                            MouseArea {
                                                id: modeItemMA
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    welcomeDialog.selectedModeIndex = index;
                                                    // TODO: Apply mode when settings service supports it
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }
                        }

                        // ========================================
                        // Step 3: Bar Style
                        // ========================================
                        ColumnLayout {
                            spacing: 0

                            Text {
                                text: "Select Panel Style"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 24
                                font.weight: Font.Medium
                                color: M3Theme.m3OnSurface
                            }

                            Text {
                                Layout.topMargin: 8
                                text: "Choose how your top bar should look."
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 14
                                color: M3Theme.m3OnSurfaceVariant
                            }

                            Item { Layout.preferredHeight: 24 }

                            // Bar style options
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Repeater {
                                    model: [
                                        { id: "full", name: "Full Width", desc: "Edge-to-edge classic bar", icon: "view_day" },
                                        { id: "pill", name: "Floating Pill", desc: "Compact centered design", icon: "lens_blur" },
                                        { id: "islands", name: "Islands", desc: "Separated widget groups", icon: "view_module" }
                                    ]

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 72
                                        radius: 16
                                        color: index === welcomeDialog.selectedBarStyle ? M3Theme.m3PrimaryContainer : (barStyleMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh)
                                        border.color: index === welcomeDialog.selectedBarStyle ? M3Theme.m3Primary : "transparent"
                                        border.width: 2
                                        
                                        Behavior on color { ColorAnimation { duration: 150 } }

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 14
                                            spacing: 14

                                            Rectangle {
                                                width: 48
                                                height: 48
                                                radius: 14
                                                color: index === welcomeDialog.selectedBarStyle ? M3Theme.m3Primary : M3Theme.m3SurfaceContainerHighest

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: modelData.icon
                                                    font.family: "Material Symbols Outlined"
                                                    font.pixelSize: 24
                                                    color: index === welcomeDialog.selectedBarStyle ? M3Theme.m3OnPrimary : M3Theme.m3OnSurfaceVariant
                                                }
                                            }

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 2

                                                Text {
                                                    text: modelData.name
                                                    font.family: M3Theme.fontFamily
                                                    font.pixelSize: 15
                                                    font.weight: Font.Medium
                                                    color: index === welcomeDialog.selectedBarStyle ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurface
                                                }

                                                Text {
                                                    text: modelData.desc
                                                    font.family: M3Theme.fontFamily
                                                    font.pixelSize: 13
                                                    color: index === welcomeDialog.selectedBarStyle ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                                                    opacity: 0.8
                                                }
                                            }

                                            Rectangle {
                                                width: 24
                                                height: 24
                                                radius: 12
                                                color: index === welcomeDialog.selectedBarStyle ? M3Theme.m3Primary : "transparent"
                                                border.color: index !== welcomeDialog.selectedBarStyle ? M3Theme.m3OutlineVariant : "transparent"
                                                border.width: 2

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "check"
                                                    font.family: "Material Symbols Outlined"
                                                    font.pixelSize: 16
                                                    color: M3Theme.m3OnPrimary
                                                    visible: index === welcomeDialog.selectedBarStyle
                                                }
                                            }
                                        }

                                        MouseArea {
                                            id: barStyleMA
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: welcomeDialog.selectedBarStyle = index
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }
                        }

                        // ========================================
                        // Step 4: Quick Settings
                        // ========================================
                        ColumnLayout {
                            spacing: 0
                            
                            // Track wallpaper path
                            property string wallpaperPath: Service.SettingsService.wallpaperPath || (Quickshell.env("HOME") + "/Pictures/Wallpapers")

                            Text {
                                text: "Quick Settings"
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 24
                                font.weight: Font.Medium
                                color: M3Theme.m3OnSurface
                            }

                            Text {
                                Layout.topMargin: 8
                                text: "Configure some common preferences."
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 14
                                color: M3Theme.m3OnSurfaceVariant
                            }

                            Item { Layout.preferredHeight: 20 }

                            // Wallpaper folder location
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 72
                                radius: 16
                                color: M3Theme.m3SurfaceContainerHigh

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 16
                                    anchors.rightMargin: 16
                                    spacing: 12

                                    Rectangle {
                                        width: 40
                                        height: 40
                                        radius: 12
                                        color: M3Theme.m3PrimaryContainer

                                        Text {
                                            anchors.centerIn: parent
                                            text: "folder"
                                            font.family: "Material Symbols Outlined"
                                            font.pixelSize: 22
                                            color: M3Theme.m3OnPrimaryContainer
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2

                                        Text {
                                            text: "Wallpaper Folder"
                                            font.family: M3Theme.fontFamily
                                            font.pixelSize: 14
                                            font.weight: Font.Medium
                                            color: M3Theme.m3OnSurface
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: parent.parent.parent.parent.wallpaperPath.replace(Quickshell.env("HOME"), "~")
                                            font.family: M3Theme.fontFamily
                                            font.pixelSize: 12
                                            color: M3Theme.m3OnSurfaceVariant
                                            elide: Text.ElideMiddle
                                        }
                                    }

                                    Rectangle {
                                        width: 36
                                        height: 36
                                        radius: 18
                                        color: wpFolderMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                                        Text {
                                            anchors.centerIn: parent
                                            text: "edit"
                                            font.family: "Material Symbols Outlined"
                                            font.pixelSize: 18
                                            color: M3Theme.m3OnSurfaceVariant
                                        }

                                        MouseArea {
                                            id: wpFolderMA
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: folderInputDialog.open()
                                        }
                                    }
                                }
                            }

                            Item { Layout.preferredHeight: 16 }

                            // Settings toggles
                            Rectangle {
                                Layout.fillWidth: true
                                radius: 16
                                color: M3Theme.m3SurfaceContainerHigh
                                Layout.preferredHeight: settingsTogglesCol.implicitHeight + 16

                                ColumnLayout {
                                    id: settingsTogglesCol
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.topMargin: 8
                                    anchors.leftMargin: 4
                                    anchors.rightMargin: 4
                                    spacing: 0

                                    Repeater {
                                        model: [
                                            { icon: "blur_on", title: "Blur Effects", desc: "Enable background blur", setting: "blur" },
                                            { icon: "animation", title: "Animations", desc: "Smooth transitions", setting: "animations" },
                                            { icon: "battery_saver", title: "Battery Saver", desc: "Reduce effects on battery", setting: "batterySaver" }
                                        ]

                                        Rectangle {
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 56
                                            radius: 12
                                            color: settingToggleMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                                            property bool isEnabled: {
                                                if (modelData.setting === "blur") return Service.SettingsService.enableBlur;
                                                if (modelData.setting === "animations") return Service.SettingsService.enableAnimations;
                                                if (modelData.setting === "batterySaver") return Service.SettingsService.batterySaver;
                                                return true;
                                            }

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 12
                                                anchors.rightMargin: 12
                                                spacing: 12

                                                // Fixed width icon container for alignment
                                                Item {
                                                    Layout.preferredWidth: 24
                                                    Layout.preferredHeight: 24

                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: modelData.icon
                                                        font.family: "Material Symbols Outlined"
                                                        font.pixelSize: 22
                                                        color: M3Theme.m3OnSurfaceVariant
                                                    }
                                                }

                                                ColumnLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 1

                                                    Text {
                                                        text: modelData.title
                                                        font.family: M3Theme.fontFamily
                                                        font.pixelSize: 14
                                                        font.weight: Font.Medium
                                                        color: M3Theme.m3OnSurface
                                                    }

                                                    Text {
                                                        text: modelData.desc
                                                        font.family: M3Theme.fontFamily
                                                        font.pixelSize: 11
                                                        color: M3Theme.m3OnSurfaceVariant
                                                    }
                                                }

                                                // Toggle switch - fixed width for alignment
                                                Item {
                                                    Layout.preferredWidth: 48
                                                    Layout.preferredHeight: 28

                                                    Rectangle {
                                                        anchors.fill: parent
                                                        radius: 14
                                                        color: parent.parent.parent.isEnabled ? M3Theme.m3Primary : M3Theme.m3OutlineVariant
                                                        
                                                        Behavior on color { ColorAnimation { duration: 150 } }

                                                        Rectangle {
                                                            x: parent.parent.parent.parent.parent.isEnabled ? parent.width - width - 3 : 3
                                                            anchors.verticalCenter: parent.verticalCenter
                                                            width: 22
                                                            height: 22
                                                            radius: 11
                                                            color: "#FFFFFF"
                                                            
                                                            Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                                        }
                                                    }
                                                }
                                            }

                                            MouseArea {
                                                id: settingToggleMA
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    if (modelData.setting === "blur") {
                                                        Service.SettingsService.enableBlur = !Service.SettingsService.enableBlur;
                                                    } else if (modelData.setting === "animations") {
                                                        Service.SettingsService.enableAnimations = !Service.SettingsService.enableAnimations;
                                                    } else if (modelData.setting === "batterySaver") {
                                                        Service.SettingsService.batterySaver = !Service.SettingsService.batterySaver;
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true; Layout.minimumHeight: 16 }

                            // Folder input dialog (inline)
                            Rectangle {
                                id: folderInputDialog
                                Layout.fillWidth: true
                                Layout.preferredHeight: visible ? 100 : 0
                                radius: 16
                                color: M3Theme.m3TertiaryContainer
                                visible: false
                                clip: true
                                
                                Behavior on Layout.preferredHeight { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                                
                                function open() { visible = true; folderPathInput.forceActiveFocus(); }
                                function close() { visible = false; }

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 16
                                    spacing: 12

                                    Text {
                                        text: "Enter wallpaper folder path:"
                                        font.family: M3Theme.fontFamily
                                        font.pixelSize: 12
                                        color: M3Theme.m3OnTertiaryContainer
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 8

                                        Rectangle {
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 40
                                            radius: 10
                                            color: M3Theme.m3Surface

                                            TextInput {
                                                id: folderPathInput
                                                anchors.fill: parent
                                                anchors.margins: 10
                                                font.family: M3Theme.fontFamily
                                                font.pixelSize: 13
                                                color: M3Theme.m3OnSurface
                                                text: parent.parent.parent.parent.parent.wallpaperPath
                                                verticalAlignment: Text.AlignVCenter
                                                selectByMouse: true
                                            }
                                        }

                                        Rectangle {
                                            width: 40
                                            height: 40
                                            radius: 10
                                            color: M3Theme.m3Primary

                                            Text {
                                                anchors.centerIn: parent
                                                text: "check"
                                                font.family: "Material Symbols Outlined"
                                                font.pixelSize: 20
                                                color: M3Theme.m3OnPrimary
                                            }

                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    Service.SettingsService.wallpaperPath = folderPathInput.text;
                                                    folderInputDialog.close();
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ========================================
                    // Navigation Buttons
                    // ========================================
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 24
                        spacing: 12

                        // Back button
                        Rectangle {
                            Layout.preferredWidth: 100
                            Layout.preferredHeight: 44
                            radius: 22
                            color: backBtnMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"
                            visible: welcomeDialog.currentStep > 0

                            RowLayout {
                                anchors.centerIn: parent
                                spacing: 4

                                Text {
                                    text: "arrow_back"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 18
                                    color: M3Theme.m3OnSurfaceVariant
                                }

                                Text {
                                    text: "Back"
                                    font.family: "Google Sans"
                                    font.pixelSize: 14
                                    font.weight: Font.Medium
                                    color: M3Theme.m3OnSurfaceVariant
                                }
                            }

                            MouseArea {
                                id: backBtnMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: welcomeDialog.prevStep()
                            }
                        }

                        Item { Layout.fillWidth: true }

                        // Skip
                        Rectangle {
                            Layout.preferredWidth: 70
                            Layout.preferredHeight: 44
                            radius: 22
                            color: "transparent"
                            visible: welcomeDialog.currentStep < welcomeDialog.totalSteps - 1

                            Text {
                                anchors.centerIn: parent
                                text: "Skip"
                                font.family: "Google Sans"
                                font.pixelSize: 14
                                font.weight: Font.Medium
                                color: M3Theme.m3OnSurfaceVariant
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: welcomeDialog.close()
                            }
                        }

                        // Next/Finish button
                        Rectangle {
                            Layout.preferredWidth: welcomeDialog.currentStep === welcomeDialog.totalSteps - 1 ? 150 : 130
                            Layout.preferredHeight: 44
                            radius: 22
                            color: nextBtnMA.containsMouse ? Qt.lighter(M3Theme.m3Primary, 1.1) : M3Theme.m3Primary

                            Behavior on Layout.preferredWidth {
                                NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                            }

                            RowLayout {
                                anchors.centerIn: parent
                                spacing: 6

                                Text {
                                    text: {
                                        if (welcomeDialog.currentStep === welcomeDialog.totalSteps - 1) return "Start Coding";
                                        if (welcomeDialog.currentStep === 0) return "Get Started";
                                        return "Continue";
                                    }
                                    font.family: "Google Sans"
                                    font.pixelSize: 14
                                    font.weight: Font.Medium
                                    color: M3Theme.m3OnPrimary
                                }

                                Text {
                                    text: welcomeDialog.currentStep === welcomeDialog.totalSteps - 1 ? "rocket_launch" : "arrow_forward"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 18
                                    color: M3Theme.m3OnPrimary
                                }
                            }

                            MouseArea {
                                id: nextBtnMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: welcomeDialog.nextStep()
                            }
                        }
                    }
                }
            }
        }
    }
}
