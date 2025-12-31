import QtQuick
import QtQuick.Layouts
import "../theme"

// ============================================================================
// Section - Material 3 styled section component for grouping content
// ============================================================================
// A container for grouping related content with an optional header.
//
// Usage:
//   Section {
//       title: "Settings"
//
//       content: ColumnLayout {
//           ListItem { title: "Option 1" }
//           ListItem { title: "Option 2" }
//       }
//   }
//
//   // With subtitle and action
//   Section {
//       title: "Notifications"
//       subtitle: "Manage your notifications"
//       actionText: "See all"
//       onActionClicked: showAllNotifications()
//
//       content: ColumnLayout { /* ... */ }
//   }
// ============================================================================

Item {
    id: section

    // ========================================
    // Public Properties
    // ========================================

    // Section title (optional)
    property string title: ""

    // Subtitle/description (optional)
    property string subtitle: ""

    // Leading icon (Material Symbol)
    property string icon: ""

    // Action button text (optional)
    property string actionText: ""

    // Action button icon (optional)
    property string actionIcon: ""

    // Collapsible section
    property bool collapsible: false
    property bool collapsed: false

    // Show divider above section
    property bool showTopDivider: false

    // Show divider below section
    property bool showBottomDivider: false

    // Content padding
    property int contentPadding: 0
    property int headerPadding: 16

    // Content component
    property alias content: contentLoader.sourceComponent
    property alias contentItem: contentLoader.item

    // ========================================
    // Signals
    // ========================================

    signal actionClicked
    signal headerClicked
    signal collapseToggled(bool isCollapsed)

    // ========================================
    // Computed Properties
    // ========================================

    readonly property bool hasTitle: title !== ""
    readonly property bool hasSubtitle: subtitle !== ""
    readonly property bool hasIcon: icon !== ""
    readonly property bool hasAction: actionText !== "" || actionIcon !== ""
    readonly property bool hasHeader: hasTitle || hasSubtitle || hasIcon

    readonly property int headerHeight: hasHeader ? (hasSubtitle ? 64 : 48) : 0

    // ========================================
    // Visual Configuration
    // ========================================

    implicitWidth: 360
    implicitHeight: sectionColumn.implicitHeight

    // ========================================
    // Content Layout
    // ========================================

    ColumnLayout {
        id: sectionColumn
        anchors.fill: parent
        spacing: 0

        // Top divider
        Rectangle {
            visible: showTopDivider
            Layout.fillWidth: true
            height: 1
            color: M3Theme.m3OutlineVariant
            opacity: 0.5
        }

        // Section header
        Rectangle {
            visible: hasHeader
            Layout.fillWidth: true
            Layout.preferredHeight: headerHeight

            color: "transparent"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: headerPadding
                anchors.rightMargin: headerPadding
                spacing: 16

                // Leading icon
                Text {
                    visible: hasIcon
                    text: icon
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 24
                    color: M3Theme.m3Primary
                    Layout.alignment: Qt.AlignVCenter
                }

                // Title and subtitle
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 2

                    Text {
                        visible: hasTitle
                        Layout.fillWidth: true
                        text: title
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        font.letterSpacing: 0.1
                        color: M3Theme.m3OnSurfaceVariant
                        elide: Text.ElideRight
                    }

                    Text {
                        visible: hasSubtitle
                        Layout.fillWidth: true
                        text: subtitle
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 12
                        color: M3Theme.m3OnSurfaceVariant
                        opacity: 0.8
                        elide: Text.ElideRight
                    }
                }

                // Collapse indicator
                Rectangle {
                    visible: collapsible
                    width: 32
                    height: 32
                    radius: 16
                    color: collapseMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
                    Layout.alignment: Qt.AlignVCenter

                    Text {
                        anchors.centerIn: parent
                        text: collapsed ? "expand_more" : "expand_less"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: M3Theme.m3OnSurfaceVariant

                        Behavior on text {
                            SequentialAnimation {
                                NumberAnimation {
                                    target: parent
                                    property: "opacity"
                                    to: 0
                                    duration: 75
                                }
                                PropertyAction {}
                                NumberAnimation {
                                    target: parent
                                    property: "opacity"
                                    to: 1
                                    duration: 75
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: collapseMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            section.collapsed = !section.collapsed;
                            section.collapseToggled(section.collapsed);
                        }
                    }
                }

                // Action button
                Rectangle {
                    visible: hasAction && !collapsible
                    Layout.preferredWidth: actionRow.implicitWidth + 16
                    Layout.preferredHeight: 32
                    Layout.alignment: Qt.AlignVCenter

                    radius: 16
                    color: actionMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                    Row {
                        id: actionRow
                        anchors.centerIn: parent
                        spacing: 4

                        Text {
                            visible: actionIcon !== ""
                            anchors.verticalCenter: parent.verticalCenter
                            text: actionIcon
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 18
                            color: M3Theme.m3Primary
                        }

                        Text {
                            visible: actionText !== ""
                            anchors.verticalCenter: parent.verticalCenter
                            text: actionText
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: M3Theme.m3Primary
                        }
                    }

                    MouseArea {
                        id: actionMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: section.actionClicked()
                    }
                }
            }

            // Header click area (for collapsible)
            MouseArea {
                anchors.fill: parent
                enabled: collapsible
                cursorShape: collapsible ? Qt.PointingHandCursor : Qt.ArrowCursor
                z: -1

                onClicked: {
                    if (collapsible) {
                        section.collapsed = !section.collapsed;
                        section.collapseToggled(section.collapsed);
                        section.headerClicked();
                    }
                }
            }
        }

        // Content area
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: collapsed ? 0 : contentLoader.implicitHeight
            clip: true

            Behavior on Layout.preferredHeight {
                NumberAnimation {
                    duration: M3Theme.animMedium
                    easing.type: Easing.OutCubic
                }
            }

            Loader {
                id: contentLoader
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: contentPadding
                anchors.rightMargin: contentPadding

                opacity: collapsed ? 0 : 1

                Behavior on opacity {
                    NumberAnimation {
                        duration: M3Theme.animNormal
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        // Bottom divider
        Rectangle {
            visible: showBottomDivider
            Layout.fillWidth: true
            height: 1
            color: M3Theme.m3OutlineVariant
            opacity: 0.5
        }
    }

    // ========================================
    // Public Functions
    // ========================================

    function expand() {
        if (collapsible && collapsed) {
            collapsed = false;
            collapseToggled(false);
        }
    }

    function collapse() {
        if (collapsible && !collapsed) {
            collapsed = true;
            collapseToggled(true);
        }
    }

    function toggle() {
        if (collapsible) {
            collapsed = !collapsed;
            collapseToggled(collapsed);
        }
    }
}
