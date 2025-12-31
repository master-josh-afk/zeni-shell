import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// SearchField - Material 3 styled search input component
// ============================================================================
// A search bar component optimized for search functionality.
//
// Usage:
//   SearchField {
//       placeholder: "Search..."
//       onSearchRequested: performSearch(text)
//   }
//
//   SearchField {
//       placeholder: "Search apps"
//       showClearButton: true
//       onTextChanged: filterResults(text)
//   }
// ============================================================================

Rectangle {
    id: searchField

    // ========================================
    // Public Properties
    // ========================================

    // Text content
    property alias text: input.text
    property string placeholder: "Search"

    // State
    property bool enabled: true
    readonly property bool hasFocus: input.activeFocus
    readonly property bool hasText: input.text !== ""

    // Visual options
    property bool showSearchIcon: true
    property bool showClearButton: true
    property string leadingIcon: "search"

    // Focus management
    property alias inputFocus: input.focus

    // ========================================
    // Signals
    // ========================================

    signal textEdited(string newText)
    signal searchRequested(string query)
    signal cleared

    // ========================================
    // Computed Properties
    // ========================================

    readonly property int fieldHeight: 48
    readonly property int iconSize: 22
    readonly property int horizontalPadding: 16

    readonly property color backgroundColor: hasFocus ? M3Theme.m3SurfaceContainerHighest : M3Theme.m3SurfaceContainerHigh

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: 360
    implicitHeight: fieldHeight

    radius: fieldHeight / 2
    color: backgroundColor

    opacity: enabled ? 1 : 0.6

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

        // Leading search icon
        Text {
            visible: showSearchIcon
            text: leadingIcon
            font.family: "Material Symbols Outlined"
            font.pixelSize: iconSize
            color: hasFocus ? M3Theme.m3Primary : M3Theme.m3OnSurfaceVariant
            Layout.alignment: Qt.AlignVCenter

            Behavior on color {
                ColorAnimation {
                    duration: M3Theme.animNormal
                }
            }
        }

        // Text input
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // Placeholder
            Text {
                visible: !hasText
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: placeholder
                font.family: M3Theme.fontFamily
                font.pixelSize: 16
                color: M3Theme.m3OnSurfaceVariant
                opacity: 0.7
            }

            // Actual input
            TextInput {
                id: input
                anchors.fill: parent
                anchors.leftMargin: 0
                anchors.rightMargin: 0
                verticalAlignment: TextInput.AlignVCenter

                font.family: M3Theme.fontFamily
                font.pixelSize: 16
                color: M3Theme.m3OnSurface
                selectionColor: M3Theme.m3Primary
                selectedTextColor: M3Theme.m3OnPrimary
                clip: true

                enabled: searchField.enabled

                onTextChanged: searchField.textEdited(text)

                onAccepted: {
                    searchField.searchRequested(text);
                }

                // Handle keyboard shortcuts
                Keys.onEscapePressed: {
                    if (hasText) {
                        clear();
                    } else {
                        focus = false;
                    }
                }
            }
        }

        // Clear button
        Rectangle {
            visible: showClearButton && hasText
            width: 32
            height: 32
            radius: 16
            color: clearButtonMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
            Layout.alignment: Qt.AlignVCenter

            opacity: hasText ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: M3Theme.animNormal
                }
            }

            Text {
                anchors.centerIn: parent
                text: "close"
                font.family: "Material Symbols Outlined"
                font.pixelSize: 20
                color: M3Theme.m3OnSurfaceVariant
            }

            MouseArea {
                id: clearButtonMA
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onClicked: {
                    searchField.clear();
                }
            }
        }
    }

    // ========================================
    // Click to focus
    // ========================================

    MouseArea {
        anchors.fill: parent
        onClicked: input.forceActiveFocus()
        propagateComposedEvents: true
        z: -1
    }

    // ========================================
    // Public Functions
    // ========================================

    function clear() {
        input.text = "";
        searchField.cleared();
    }

    function selectAll() {
        input.selectAll();
    }

    function forceActiveFocus() {
        input.forceActiveFocus();
    }
}
