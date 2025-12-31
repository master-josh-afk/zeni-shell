import QtQuick
import QtQuick.Controls

import "."

// Material 3 Button Component
Rectangle {
    id: button
    
    // Properties
    property string text: ""
    property bool highlighted: false
    property bool enabled: true
    
    // Signals
    signal clicked()
    
    // Style properties
    property color buttonColor: M3Theme.m3Primary
    property color textColor: M3Theme.m3OnPrimary
    property color disabledColor: M3Theme.m3SurfaceContainer
    property color disabledTextColor: M3Theme.m3OnSurfaceVariant
    
    width: Math.max(80, textMetrics.width + 32)
    height: 36
    radius: height / 2
    
    color: {
        if (!enabled) return disabledColor
        if (mouseArea.pressed) return Qt.lighter(buttonColor, 1.1)
        return buttonColor
    }
    
    border.color: M3Theme.m3Outline
    border.width: enabled ? 0 : 1
    
    Behavior on color {
        ColorAnimation { duration: M3Theme.animNormal }
    }
    
    // Scale animation on press
    scale: (mouseArea.pressed && enabled) ? 0.95 : 1.0
    
    Behavior on scale {
        NumberAnimation { duration: M3Theme.animFast; easing.type: Easing.OutCubic }
    }
    
    TextMetrics {
        id: textMetrics
        font: label.font
        text: button.text
    }
    
    Text {
        id: label
        anchors.centerIn: parent
        text: button.text
        
        color: enabled ? textColor : disabledTextColor
        
        font.family: M3Theme.fontFamily
        font.pixelSize: 14
        font.weight: Font.Medium
        
        Behavior on color {
            ColorAnimation { duration: M3Theme.animNormal }
        }
    }
    
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        
        onClicked: {
            if (enabled) {
                button.clicked()
            }
        }
    }
}
