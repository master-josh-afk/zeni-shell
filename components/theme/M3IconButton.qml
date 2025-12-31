import QtQuick
import QtQuick.Controls

import "."

// Material 3 Icon Button Component
Rectangle {
    id: iconButton
    
    // Properties
    property string icon: ""
    property string tooltip: ""
    property bool highlighted: false
    property bool isActive: false
    property int iconSize: 22
    
    // Signals
    signal clicked()
    
    width: 36
    height: 36
    radius: width / 2
    
    color: {
        if (isActive) return M3Theme.m3SecondaryContainer
        if (highlighted && mouseArea.containsMouse) return M3Theme.m3TertiaryContainer
        if (mouseArea.containsMouse) return M3Theme.m3SurfaceContainerHighest
        if (highlighted) return M3Theme.m3SurfaceContainerHighest
        return "transparent"
    }
    
    Behavior on color {
        ColorAnimation { duration: M3Theme.animNormal }
    }
    
    // Scale animation on press
    scale: mouseArea.pressed ? 0.92 : 1.0
    
    Behavior on scale {
        NumberAnimation { duration: M3Theme.animFast; easing.type: Easing.OutCubic }
    }
    
    // Material Symbols Icon - M3 Style
    // Per Material 3 guidelines: use FILLED icons in system bars for better visibility
    Text {
        id: iconText
        anchors.centerIn: parent
        text: iconButton.icon
        
        color: {
            if (isActive) return M3Theme.m3OnSecondaryContainer
            if (highlighted && mouseArea.containsMouse) return M3Theme.m3OnTertiaryContainer
            if (mouseArea.containsMouse) return M3Theme.m3OnSurface
            return M3Theme.m3OnSurfaceVariant
        }
        
        // Material Symbols uses ligatures - just use icon name as text
        // Using Outlined variant with FILL=1 for M3 filled style
        font.family: "Material Symbols Outlined"
        font.pixelSize: iconButton.iconSize
        
        Behavior on color {
            ColorAnimation { duration: M3Theme.animNormal }
        }
    }
    
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        
        onClicked: {
            iconButton.clicked()    
        }
    }
    
    // Tooltip - only show when NOT active
    ToolTip {
        id: buttonTooltip
        visible: mouseArea.containsMouse && tooltip !== "" && !isActive && !mouseArea.pressed
        text: tooltip
        delay: 800
        
        background: Rectangle {
            color: M3Theme.m3SurfaceContainerHighest
            radius: 8
            border.color: M3Theme.m3OutlineVariant
            border.width: 1
        }
        
        contentItem: Text {
            text: buttonTooltip.text
            color: M3Theme.m3OnSurface
            font.family: M3Theme.fontFamily
            font.pixelSize: 12
        }
    }
}
