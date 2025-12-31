pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Calendar Service - Integrates with Evolution Data Server for calendar events
Singleton {
    id: root

    // Core state
    property var events: []
    property var calendars: []
    property bool loading: false
    property bool available: false
    property string lastError: ""

    // Python scripts
    readonly property string checkScript: Quickshell.shellDir + "/bin/check-calendar.py"
    readonly property string listScript: Quickshell.shellDir + "/bin/list-calendars.py"
    readonly property string eventsScript: Quickshell.shellDir + "/bin/calendar-events.py"

    Component.onCompleted: {
        console.log("[Calendar] Service started");
        checkAvailability();
    }

    // Auto-refresh timer (every 5 minutes)
    Timer {
        id: refreshTimer
        interval: 300000
        running: root.available
        repeat: true
        onTriggered: root.loadEvents()
    }

    // Check if EDS libraries are available
    function checkAvailability() {
        availabilityProcess.running = true;
    }

    // Load calendar list
    function loadCalendars() {
        listCalendarsProcess.running = true;
    }

    // Load events for a date range
    function loadEvents(daysAhead, daysBehind) {
        if (loading || !available) return;
        
        daysAhead = daysAhead || 31;
        daysBehind = daysBehind || 14;
        
        loading = true;
        lastError = "";

        var now = new Date();
        var startDate = new Date(now.getTime() - (daysBehind * 24 * 60 * 60 * 1000));
        var endDate = new Date(now.getTime() + (daysAhead * 24 * 60 * 60 * 1000));

        loadEventsProcess.startTime = Math.floor(startDate.getTime() / 1000);
        loadEventsProcess.endTime = Math.floor(endDate.getTime() / 1000);
        loadEventsProcess.running = true;
    }

    // Get events for a specific date
    function getEventsForDate(year, month, day) {
        if (!available || events.length === 0) return [];
        
        var targetDate = new Date(year, month, day);
        var targetStart = Math.floor(new Date(targetDate.getFullYear(), targetDate.getMonth(), targetDate.getDate()).getTime() / 1000);
        var targetEnd = targetStart + 86400;
        
        return events.filter(function(event) {
            return (event.start >= targetStart && event.start < targetEnd) ||
                   (event.end > targetStart && event.end <= targetEnd) ||
                   (event.start < targetStart && event.end > targetEnd);
        });
    }

    // Check if a date has events
    function hasEventsOnDate(year, month, day) {
        return getEventsForDate(year, month, day).length > 0;
    }

    // Check if event is all-day
    function isAllDayEvent(event) {
        var duration = event.end - event.start;
        var startDate = new Date(event.start * 1000);
        var isAtMidnight = startDate.getHours() === 0 && startDate.getMinutes() === 0;
        return duration === 86400 && isAtMidnight;
    }

    // Format event time
    function formatEventTime(timestamp, use12h) {
        var date = new Date(timestamp * 1000);
        if (use12h) {
            return Qt.formatDateTime(date, "h:mm AP");
        }
        return Qt.formatDateTime(date, "HH:mm");
    }

    // Process: Check availability
    Process {
        id: availabilityProcess
        running: false
        command: ["sh", "-c", "command -v python3 >/dev/null 2>&1 && python3 " + root.checkScript + " || echo 'unavailable: python3 not installed'"]

        stdout: SplitParser {
            onRead: data => {
                var result = data.trim();
                root.available = (result === "available");
                
                if (root.available) {
                    console.log("[Calendar] EDS libraries available");
                    root.loadCalendars();
                } else {
                    console.log("[Calendar] EDS not available:", result);
                    root.lastError = "Evolution Data Server not installed";
                }
            }
        }
    }

    // Process: List calendars
    Process {
        id: listCalendarsProcess
        running: false
        command: ["python3", root.listScript]

        stdout: SplitParser {
            onRead: data => {
                try {
                    var result = JSON.parse(data.trim());
                    root.calendars = result;
                    console.log("[Calendar] Found", result.length, "calendar(s)");
                    
                    if (result.length > 0) {
                        root.loadEvents();
                    }
                } catch (e) {
                    console.log("[Calendar] Failed to parse calendars:", e);
                    root.lastError = "Failed to parse calendar list";
                }
            }
        }
    }

    // Process: Load events
    Process {
        id: loadEventsProcess
        running: false
        property int startTime: 0
        property int endTime: 0

        command: ["python3", root.eventsScript, startTime.toString(), endTime.toString()]

        stdout: SplitParser {
            onRead: data => {
                root.loading = false;
                
                try {
                    var result = JSON.parse(data.trim());
                    root.events = result;
                    console.log("[Calendar] Loaded", result.length, "event(s)");
                } catch (e) {
                    console.log("[Calendar] Failed to parse events:", e);
                    root.lastError = "Failed to parse events";
                }
            }
        }

        onExited: {
            root.loading = false;
        }
    }
}
