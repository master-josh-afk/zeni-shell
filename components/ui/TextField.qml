import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// TextField - Material 3 styled text input component
// ============================================================================
// A text input field following Material Design 3 guidelines.
//
// Usage:
//   TextField {
//       placeholder: "Enter your name"
//       onTextChanged: console.log("Text:", text)
//   }
//
//   // With label and icon
//   TextField {
//       label: "Email"
//       leadingIcon: "email"
//       placeholder: "example@email.com"
//       variant: "outlined"
//   }
// ============================================================================

Item {
    id: textField

    // ========================================
    // Public Properties
    // ========================================

    // Text content
    property alias text: input.text
    property string placeholder: ""
    property string label: ""

    // Variant: "filled", "outlined"
    property string variant: "filled"

    // Icons (Material Symbols)
    property string leadingIcon: ""
    property string trailingIcon: ""

    // Input configuration
    property bool password: false
    property bool readOnly: false
    property int maxLength: 32767
    property alias validator: input.validator
    property alias inputMethodHints: input.inputMethodHints
    property alias echoMode: input.echoMode

    // State
    property bool enabled: true
    property bool error: false
    property string errorText: ""
    property string supportingText: ""

    // Focus
    property alias inputFocus: input.focus
    readonly property bool hasFocus: input.activeFocus

    // ========================================
    // Signals
    // ========================================

    signal textEdited(string newText)
    signal editingFinished
    signal accepted
    signal trailingIconClicked

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool isFilled: variant === "filled"
    readonly property bool isOutlined: variant === "outlined"
    readonly property bool hasLabel: label !== ""
    readonly property bool hasLeadingIcon: leadingIcon !== ""
    readonly property bool hasTrailingIcon: trailingIcon !== ""
    readonly property bool hasError: error && errorText !== ""
    readonly property bool hasSupporting: supportingText !== "" || hasError

    readonly property int fieldHeight: 56
    readonly property int iconSize: 24
    readonly property int horizontalPadding: 16

    // Colors
    readonly property color containerColor: {
        if (!enabled)
            return M3Theme.m3SurfaceContainerHighest;
        if (isFilled) {
            return hasFocus ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh;
        }
        return "transparent";
    }

    readonly property color borderColor: {
        if (!enabled)
            return M3Theme.m3OutlineVariant;
        if (error)
            return M3Theme.m3Error;
        if (hasFocus)
            return M3Theme.m3Primary;
        return M3Theme.m3Outline;
    }

    readonly property color labelColor: {
        if (!enabled)
            return M3Theme.m3OnSurfaceVariant;
        if (error)
            return M3Theme.m3Error;
        if (hasFocus)
            return M3Theme.m3Primary;
        return M3Theme.m3OnSurfaceVariant;
    }

    readonly property color textColor: enabled ? M3Theme.m3OnSurface : M3Theme.m3OnSurfaceVariant

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: 280
    implicitHeight: fieldHeight + (hasSupporting ? supportingLabel.implicitHeight + 4 : 0)

    opacity: enabled ? 1 : 0.6

    // ========================================
    // Main Container
    // ========================================

    Rectangle {
        id: container
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: fieldHeight

        color: containerColor
        radius: isFilled ? 4 : 4

        // Top corners rounded for filled variant
        Rectangle {
            visible: isFilled
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: parent.radius
            color: parent.color
        }

        // Outlined border
        Rectangle {
            visible: isOutlined
            anchors.fill: parent
            radius: parent.radius
            color: "transparent"
            border.width: hasFocus ? 2 : 1
            border.color: borderColor

            Behavior on border.width {
                NumberAnimation {
                    duration: M3Theme.animFast
                }
            }

            Behavior on border.color {
                ColorAnimation {
                    duration: M3Theme.animNormal
                }
            }
        }

        // Filled bottom indicator
        Rectangle {
            visible: isFilled
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: hasFocus ? 2 : 1
            color: borderColor

            Behavior on height {
                NumberAnimation {
                    duration: M3Theme.animFast
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animNormal
                }
            }
        }

        Behavior on color {
            ColorAnimation {
                duration: M3Theme.animNormal
            }
        }

        // ========================================
        // Content Layout
        // ========================================

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: horizontalPadding
            anchors.rightMargin: horizontalPadding
            spacing: 12

            // Leading icon
            Text {
                visible: hasLeadingIcon
                text: leadingIcon
                font.family: M3Theme.iconFont
                font.pixelSize: iconSize
                color: hasFocus ? M3Theme.m3Primary : M3Theme.m3OnSurfaceVariant
                Layout.alignment: Qt.AlignVCenter

                Behavior on color {
                    ColorAnimation {
                        duration: M3Theme.animNormal
                    }
                }
            }

            // Input area
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                // Floating label
                Text {
                    id: floatingLabel
                    visible: hasLabel
                    text: label

                    anchors.left: parent.left
                    y: (hasFocus || input.text !== "") ? 8 : (parent.height - height) / 2

                    font.family: M3Theme.fontFamily
                    font.pixelSize: (hasFocus || input.text !== "") ? 12 : 16
                    font.weight: Font.Normal
                    color: labelColor

                    Behavior on y {
                        NumberAnimation {
                            duration: M3Theme.animNormal
                            easing.type: Easing.OutCubic
                        }
                    }

                    Behavior on font.pixelSize {
                        NumberAnimation {
                            duration: M3Theme.animNormal
                            easing.type: Easing.OutCubic
                        }
                    }

                    Behavior on color {
                        ColorAnimation {
                            duration: M3Theme.animNormal
                        }
                    }
                }

                // Placeholder
                Text {
                    visible: placeholder !== "" && input.text === "" && (!hasLabel || hasFocus)
                    text: placeholder
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: hasLabel ? 8 : 0
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 16
                    color: M3Theme.m3OnSurfaceVariant
                    opacity: 0.7
                }

                // Text input
                TextInput {
                    id: input
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: hasLabel && (hasFocus || text !== "") ? 8 : 0

                    font.family: M3Theme.fontFamily
                    font.pixelSize: 16
                    color: textColor
                    selectionColor: M3Theme.m3Primary
                    selectedTextColor: M3Theme.m3OnPrimary
                    clip: true

                    enabled: textField.enabled
                    readOnly: textField.readOnly
                    maximumLength: textField.maxLength
                    echoMode: password ? TextInput.Password : TextInput.Normal

                    onTextChanged: textField.textEdited(text)
                    onEditingFinished: textField.editingFinished()
                    onAccepted: textField.accepted()

                    Behavior on anchors.verticalCenterOffset {
                        NumberAnimation {
                            duration: M3Theme.animNormal
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }

            // Trailing icon
            Rectangle {
                visible: hasTrailingIcon
                width: 32
                height: 32
                radius: 16
                color: trailingIconMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
                Layout.alignment: Qt.AlignVCenter

                Text {
                    anchors.centerIn: parent
                    text: trailingIcon
                    font.family: M3Theme.iconFont
                    font.pixelSize: iconSize
                    color: error ? M3Theme.m3Error : M3Theme.m3OnSurfaceVariant
                }

                MouseArea {
                    id: trailingIconMA
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: textField.trailingIconClicked()
                }
            }
        }
    }

    // ========================================
    // Supporting/Error Text
    // ========================================

    Text {
        id: supportingLabel
        visible: hasSupporting
        anchors.top: container.bottom
        anchors.topMargin: 4
        anchors.left: parent.left
        anchors.leftMargin: horizontalPadding
        anchors.right: parent.right
        anchors.rightMargin: horizontalPadding

        text: hasError ? errorText : supportingText
        font.family: M3Theme.fontFamily
        font.pixelSize: 12
        color: hasError ? M3Theme.m3Error : M3Theme.m3OnSurfaceVariant
        wrapMode: Text.WordWrap
    }

    // ========================================
    // Public Functions
    // ========================================

    function clear() {
        input.text = "";
    }

    function selectAll() {
        input.selectAll();
    }

    function forceActiveFocus() {
        input.forceActiveFocus();
    }
}
