import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../../service" as Service
import "../../theme"
import "../../ui" as UI

// Material 3 Calendar Popup - Anchored to clock widget
UI.PanelPopupBase {
    id: calendarPopup

    popupWidth: 300
    popupHeight: 356

    property date selectedDate: new Date()
    property date viewDate: new Date()

    // Reset to current month when opened
    onOpened: {
        viewDate = new Date();
        selectedDate = new Date();
        if (Service.CalendarService.available) {
            Service.CalendarService.loadEvents();
        }
    }

    // Helper functions
    function isSameDate(d1, d2) {
        return d1.getFullYear() === d2.getFullYear() && 
               d1.getMonth() === d2.getMonth() && 
               d1.getDate() === d2.getDate();
    }

    function getDaysInMonth(year, month) {
        return new Date(year, month + 1, 0).getDate();
    }

    function getFirstDayOfMonth(year, month) {
        return new Date(year, month, 1).getDay();
    }

    content: Column {
        id: contentColumn
        anchors.fill: parent
        spacing: 10

        // Header with current date display
        Rectangle {
            width: parent.width
            height: 60
            radius: 14
            color: M3Theme.m3PrimaryContainer

            Column {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 2

                Text {
                    text: Qt.formatDateTime(new Date(), "dddd")
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: M3Theme.m3OnPrimaryContainer
                    opacity: 0.8
                }

                Text {
                    text: Qt.formatDateTime(new Date(), "MMMM d, yyyy")
                    font.family: M3Theme.fontFamily
                    font.pixelSize: 18
                    font.weight: Font.Medium
                    color: M3Theme.m3OnPrimaryContainer
                }
            }
        }

        // Month navigation
        Row {
            width: parent.width
            height: 32

            Text {
                text: Qt.formatDateTime(viewDate, "MMMM yyyy")
                font.family: M3Theme.fontFamily
                font.pixelSize: 14
                font.weight: Font.Medium
                color: M3Theme.m3OnSurface
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - navButtons.width
            }

            Row {
                id: navButtons
                spacing: 2
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    width: 30
                    height: 30
                    radius: 15
                    color: prevMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "chevron_left"
                        font.family: M3Theme.iconFont
                        font.pixelSize: 18
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: prevMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            var d = new Date(viewDate);
                            d.setMonth(d.getMonth() - 1);
                            viewDate = d;
                        }
                    }
                }

                Rectangle {
                    width: 30
                    height: 30
                    radius: 15
                    color: todayMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "today"
                        font.family: M3Theme.iconFont
                        font.pixelSize: 16
                        color: M3Theme.m3Primary
                    }

                    MouseArea {
                        id: todayMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            viewDate = new Date();
                            selectedDate = new Date();
                        }
                    }
                }

                Rectangle {
                    width: 30
                    height: 30
                    radius: 15
                    color: nextMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "chevron_right"
                        font.family: M3Theme.iconFont
                        font.pixelSize: 18
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: nextMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            var d = new Date(viewDate);
                            d.setMonth(d.getMonth() + 1);
                            viewDate = d;
                        }
                    }
                }
            }
        }

        // Day headers
        Row {
            width: parent.width

            Repeater {
                model: ["S", "M", "T", "W", "T", "F", "S"]

                Item {
                    width: parent.width / 7
                    height: 20

                    Text {
                        anchors.centerIn: parent
                        text: modelData
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: M3Theme.m3Primary
                    }
                }
            }
        }

        // Calendar grid - always 6 rows
        Grid {
            id: calendarGrid
            width: parent.width
            columns: 7

            property int firstDay: calendarPopup.getFirstDayOfMonth(viewDate.getFullYear(), viewDate.getMonth())
            property int daysInMonth: calendarPopup.getDaysInMonth(viewDate.getFullYear(), viewDate.getMonth())

            Repeater {
                model: 42

                delegate: Item {
                    width: calendarGrid.width / 7
                    height: 32

                    property int dayNum: index - calendarGrid.firstDay + 1
                    property bool isCurrentMonth: dayNum > 0 && dayNum <= calendarGrid.daysInMonth
                    property date itemDate: new Date(viewDate.getFullYear(), viewDate.getMonth(), dayNum)
                    property bool isToday: isCurrentMonth && calendarPopup.isSameDate(itemDate, new Date())
                    property bool isSelected: isCurrentMonth && calendarPopup.isSameDate(itemDate, calendarPopup.selectedDate)
                    property bool hasEvents: isCurrentMonth && Service.CalendarService.hasEventsOnDate(
                        viewDate.getFullYear(), viewDate.getMonth(), dayNum)

                    Rectangle {
                        anchors.centerIn: parent
                        width: 28
                        height: 28
                        radius: 14

                        color: isSelected ? M3Theme.m3Primary : 
                               (isToday ? M3Theme.m3SecondaryContainer : 
                               (dayMA.containsMouse && isCurrentMonth ? M3Theme.m3SurfaceContainerHighest : "transparent"))

                        border.width: isToday && !isSelected ? 2 : 0
                        border.color: M3Theme.m3Primary

                        Text {
                            anchors.centerIn: parent
                            text: isCurrentMonth ? dayNum : ""
                            font.family: M3Theme.fontFamily
                            font.pixelSize: 12
                            font.weight: isToday || isSelected ? Font.DemiBold : Font.Normal
                            color: isSelected ? M3Theme.m3OnPrimary : 
                                   (isToday ? M3Theme.m3OnSecondaryContainer : M3Theme.m3OnSurface)
                        }

                        // Event indicator dot
                        Rectangle {
                            visible: hasEvents && !isSelected
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 1
                            width: 4
                            height: 4
                            radius: 2
                            color: isToday ? M3Theme.m3OnSecondaryContainer : M3Theme.m3Primary
                        }

                        MouseArea {
                            id: dayMA
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: isCurrentMonth
                            cursorShape: isCurrentMonth ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: if (isCurrentMonth) calendarPopup.selectedDate = itemDate
                        }
                    }
                }
            }
        }
    }
}
