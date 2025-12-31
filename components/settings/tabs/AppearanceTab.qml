import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import "../../theme"
import ".." as Settings
import "../../../service" as Service

// Appearance Settings Tab
ColumnLayout {
    id: root
    spacing: 16

    // Color Source Section (Wallpaper vs Predefined)
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: colorSourceColumn.implicitHeight + 32
        radius: 20
        color: M3Theme.m3SurfaceContainerHigh

        ColumnLayout {
            id: colorSourceColumn
            anchors.fill: parent
            anchors.margins: 16
            spacing: 16

            // Section Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Rectangle {
                    width: 36
                    height: 36
                    radius: 10
                    color: M3Theme.m3PrimaryContainer

                    Text {
                        anchors.centerIn: parent
                        text: "palette"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnPrimaryContainer
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "Color Scheme"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: M3Theme.m3OnSurface
                    }

                    Text {
                        text: "Choose colors from wallpaper or a theme"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }

               RowLayout { Layout.fillWidth: true }
               
                // Dark Mode Toggle
                Rectangle {
                    width: 36
                    height: 36
                    radius: 10
                    color: darkModeMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainer

                    Text {
                        anchors.centerIn: parent
                        text: Service.SettingsService.darkMode ? "dark_mode" : "light_mode"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: darkModeMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Service.SettingsService.setDarkMode(!Service.SettingsService.darkMode)
                    }

                    ToolTip {
                        visible: darkModeMA.containsMouse
                        text: Service.SettingsService.darkMode ? "Switch to light mode" : "Switch to dark mode"
                        delay: 500
                    }
                }
            }

            // Wallpaper Colors Option
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 64
                radius: 14
                color: Service.SettingsService.useWallpaperColors ? M3Theme.m3PrimaryContainer : (wallpaperColorsMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainer)
                border.color: Service.SettingsService.useWallpaperColors ? M3Theme.m3Primary : "transparent"
                border.width: 2

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 12

                    Rectangle {
                        width: 36
                        height: 36
                        radius: 18
                        color: Service.ColorService.primary

                        Text {
                            anchors.centerIn: parent
                            text: "auto_awesome"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: Service.ColorService.onPrimary
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: "Wallpaper Colors"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: Service.SettingsService.useWallpaperColors ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurface
                        }

                        Text {
                            text: Service.ColorService.isExtracting ? "Extracting colors..." : "Dynamic colors from your wallpaper"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 11
                            color: Service.SettingsService.useWallpaperColors ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                            opacity: Service.SettingsService.useWallpaperColors ? 0.8 : 1
                        }
                    }

                    Text {
                        text: Service.SettingsService.useWallpaperColors ? "check_circle" : "radio_button_unchecked"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: Service.SettingsService.useWallpaperColors ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                    }
                }

                MouseArea {
                    id: wallpaperColorsMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Service.ColorSchemeService.useWallpaperColors()
                }
            }

            // Predefined Schemes Grid
            Text {
                text: "PREDEFINED THEMES"
                font.family: M3Theme.fontFamily
                font.pixelSize: 11
                font.weight: Font.Bold
                font.letterSpacing: 1
                color: M3Theme.m3Primary
                Layout.topMargin: 8
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                rowSpacing: 10
                columnSpacing: 10

                Repeater {
                    model: Service.ColorSchemeService.schemes

                    delegate: Rectangle {
                        id: schemeDelegate
                        Layout.fillWidth: true
                        Layout.preferredHeight: 72
                        radius: 16
                        
                        property string schemeName: Service.ColorSchemeService.getBasename(modelData)
                        property bool isSelected: !Service.SettingsService.useWallpaperColors && Service.SettingsService.predefinedScheme === schemeName
                        property color schemeColor: Service.ColorSchemeService.getSchemeColor(schemeName)
                        
                        color: isSelected ? M3Theme.m3PrimaryContainer : (schemeItemMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainer)
                        border.color: isSelected ? M3Theme.m3Primary : "transparent"
                        border.width: 2

                        Behavior on color {
                            ColorAnimation { duration: M3Theme.animNormal }
                        }
                        RowLayout { Layout.fillWidth: true }    
                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 6

                            Rectangle {
                                Layout.alignment: Qt.AlignHCenter
                                width: 28
                                height: 28
                                radius: 14
                                color: schemeDelegate.schemeColor

                                Text {
                                    anchors.centerIn: parent
                                    text: schemeDelegate.isSelected ? "check" : ""
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 16
                                    color: "#FFFFFF"
                                }
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: schemeDelegate.schemeName
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 11
                                font.weight: schemeDelegate.isSelected ? Font.Medium : Font.Normal
                                color: schemeDelegate.isSelected ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurface
                            }
                        }

                        MouseArea {
                            id: schemeItemMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Service.ColorSchemeService.setPredefinedScheme(schemeDelegate.schemeName)
                        }
                    }
                }
            }

            // Loading indicator
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                radius: 12
                color: M3Theme.m3SurfaceContainer
                visible: Service.ColorSchemeService.scanning

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: "hourglass_empty"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    Text {
                        text: "Loading color schemes..."
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }
            }

            // Download more schemes button
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                radius: 12
                color: downloadMA.containsMouse ? M3Theme.m3PrimaryContainer : M3Theme.m3SurfaceContainer
                visible: !Service.ColorSchemeService.scanning

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 12

                    Text {
                        text: "download"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 22
                        color: downloadMA.containsMouse ? M3Theme.m3OnPrimaryContainer : M3Theme.m3Primary
                    }

                    Text {
                        Layout.fillWidth: true
                        text: "Download more themes online"
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: downloadMA.containsMouse ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurface
                    }

                    Text {
                        text: "arrow_forward"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: downloadMA.containsMouse ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurfaceVariant
                    }
                }

                MouseArea {
                    id: downloadMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Service.IpcService.openSchemeDownloader()
                }
            }

            // Info row with reload
            RowLayout {
                Layout.fillWidth: true
                visible: !Service.ColorSchemeService.scanning
                spacing: 8

                Text {
                    text: "info"
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 14
                    color: M3Theme.m3OnSurfaceVariant
                    opacity: 0.7
                }

                Text {
                    Layout.fillWidth: true
                    text: "Custom: ~/.config/zenith-shell/colorschemes/"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 10
                    color: M3Theme.m3OnSurfaceVariant
                    opacity: 0.7
                }

                Rectangle {
                    width: 24
                    height: 24
                    radius: 12
                    color: reloadMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "refresh"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 14
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: reloadMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Service.ColorSchemeService.loadColorSchemes()
                    }

                    ToolTip {
                        visible: reloadMA.containsMouse
                        text: "Reload schemes"
                        delay: 500
                    }
                }
            }
        }
    }

    // Effects Section
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: effectsColumn.implicitHeight + 32
        radius: 20
        color: M3Theme.m3SurfaceContainerHigh

        ColumnLayout {
            id: effectsColumn
            anchors.fill: parent
            anchors.margins: 16
            spacing: 4

            Text {
                text: "EFFECTS"
                font.family: M3Theme.fontFamily
                font.pixelSize: 11
                font.weight: Font.Bold
                font.letterSpacing: 1
                color: M3Theme.m3Primary
                Layout.bottomMargin: 8
            }

            Settings.SettingsToggle {
                label: "Animations"
                description: "Enable smooth transitions"
                icon: "animation"
                checked: Service.SettingsService.enableAnimations
                onToggled: Service.SettingsService.setEnableAnimations(!Service.SettingsService.enableAnimations)
            }

            Settings.SettingsToggle {
                label: "Blur Effects"
                description: "Enable background blur"
                icon: "blur_on"
                checked: Service.SettingsService.enableBlur
                onToggled: Service.SettingsService.setEnableBlur(!Service.SettingsService.enableBlur)
            }

            Settings.SettingsToggle {
                label: "24-Hour Clock"
                description: "Use 24-hour time format"
                icon: "schedule"
                checked: Service.SettingsService.use24HourFormat
                onToggled: Service.SettingsService.setUse24HourFormat(!Service.SettingsService.use24HourFormat)
            }
        }
    }

    // Font Section
    Rectangle {
        id: fontCard
        Layout.fillWidth: true
        Layout.preferredHeight: fontColumn.implicitHeight + 32
        radius: 20
        color: M3Theme.m3SurfaceContainerHigh

        property bool fontDropdownOpen: false
        readonly property string defaultFont: "Google Sans"

        ColumnLayout {
            id: fontColumn
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            // Clickable Header (dropdown trigger)
            Rectangle {
                id: fontHeaderRect
                Layout.fillWidth: true
                Layout.preferredHeight: 56
                radius: 14
                color: fontHeaderMA.containsMouse && !resetFontMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                // Background MouseArea (placed first so it's behind)
                MouseArea {
                    id: fontHeaderMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    z: 0
                    onClicked: fontCard.fontDropdownOpen = !fontCard.fontDropdownOpen
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 4
                    anchors.rightMargin: 8
                    spacing: 12
                    z: 1

                    Rectangle {
                        width: 36
                        height: 36
                        radius: 10
                        color: M3Theme.m3PrimaryContainer

                        Text {
                            anchors.centerIn: parent
                            text: "font_download"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 20
                            color: M3Theme.m3OnPrimaryContainer
                        }
                    }

                    ColumnLayout {
                        Layout.leftMargin: 4
                        spacing: 2

                        Text {
                            text: "Font Family"
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3OnSurface
                        }

                        Text {
                            text: Service.SettingsService.fontFamily
                            font.family: Service.SettingsService.fontFamily
                            font.pixelSize: 12
                            color: M3Theme.m3OnSurfaceVariant
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    // Reset button
                    Rectangle {
                        id: resetFontBtn
                        width: 32
                        height: 32
                        radius: 16
                        color: resetFontMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
                        visible: Service.SettingsService.fontFamily !== fontCard.defaultFont

                        Text {
                            anchors.centerIn: parent
                            text: "restart_alt"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        MouseArea {
                            id: resetFontMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Service.SettingsService.setFontFamily(fontCard.defaultFont)
                        }

                        ToolTip {
                            visible: resetFontMA.containsMouse
                            text: "Reset to default"
                            delay: 500
                        }
                    }

                    Text {
                        text: fontCard.fontDropdownOpen ? "expand_less" : "expand_more"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }
            }

            // Collapsible Content
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 10
                visible: fontCard.fontDropdownOpen
                opacity: fontCard.fontDropdownOpen ? 1 : 0

                Behavior on opacity {
                    NumberAnimation { duration: M3Theme.animNormal }
                }

                // Search Input
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    radius: 12
                    color: M3Theme.m3SurfaceContainer
                    border.color: fontSearchInput.activeFocus ? M3Theme.m3Primary : M3Theme.m3OutlineVariant
                    border.width: fontSearchInput.activeFocus ? 2 : 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 8

                        Text {
                            text: "search"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 20
                            color: M3Theme.m3OnSurfaceVariant
                        }

                        TextInput {
                            id: fontSearchInput
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            color: M3Theme.m3OnSurface
                            clip: true
                            selectByMouse: true

                            Text {
                                anchors.fill: parent
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Search fonts..."
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 14
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: 0.5
                                visible: !fontSearchInput.text && !fontSearchInput.activeFocus
                                verticalAlignment: Text.AlignVCenter
                            }
                        }

                        Text {
                            text: "close"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: M3Theme.m3OnSurfaceVariant
                            visible: fontSearchInput.text !== ""
                            opacity: clearSearchMA.containsMouse ? 1 : 0.6

                            MouseArea {
                                id: clearSearchMA
                                anchors.fill: parent
                                anchors.margins: -4
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: fontSearchInput.text = ""
                            }
                        }
                    }
                }

                // Font List
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 200
                    radius: 14
                    color: M3Theme.m3SurfaceContainer
                    clip: true

                    ListView {
                        id: fontListView
                        anchors.fill: parent
                        anchors.margins: 6
                        spacing: 4
                        clip: true

                        model: {
                            var fonts = Qt.fontFamilies();
                            var search = fontSearchInput.text.toLowerCase();
                            if (search === "")
                                return fonts;
                            return fonts.filter(function (f) {
                                return f.toLowerCase().indexOf(search) !== -1;
                            });
                        }

                        delegate: Rectangle {
                            width: fontListView.width
                            height: 44
                            radius: 10
                            color: {
                                var isSelected = Service.SettingsService.fontFamily === modelData;
                                if (isSelected)
                                    return M3Theme.m3PrimaryContainer;
                                if (fontItemMA.containsMouse)
                                    return M3Theme.m3SurfaceContainerHigh;
                                return "transparent";
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 12

                                Text {
                                    text: "Aa"
                                    font.family: modelData
                                    font.pixelSize: 18
                                    color: Service.SettingsService.fontFamily === modelData ? M3Theme.m3OnPrimaryContainer : M3Theme.m3Primary
                                    Layout.preferredWidth: 32
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: modelData
                                    font.family: modelData
                                    font.pixelSize: 14
                                    color: Service.SettingsService.fontFamily === modelData ? M3Theme.m3OnPrimaryContainer : M3Theme.m3OnSurface
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: "check"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 20
                                    color: M3Theme.m3OnPrimaryContainer
                                    visible: Service.SettingsService.fontFamily === modelData
                                }
                            }

                            MouseArea {
                                id: fontItemMA
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Service.SettingsService.setFontFamily(modelData)
                            }
                        }

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                            contentItem: Rectangle {
                                implicitWidth: 4
                                radius: 2
                                color: M3Theme.m3OnSurfaceVariant
                                opacity: 0.4
                            }
                        }
                    }
                }

                Text {
                    text: Qt.fontFamilies().length + " fonts available"
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 11
                    color: M3Theme.m3OnSurfaceVariant
                    opacity: 0.6
                }
            }
        }
    }
}
