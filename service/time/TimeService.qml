pragma Singleton
import QtQuick
import Quickshell
import ".." as Service

Singleton {
    id: timeService
    
    property date currentTime: new Date()
    property bool use24Hour: Service.SettingsService.use24HourFormat
    
    // Manual time formatting that respects use24Hour setting
    function formatTimeManual(date, includeSeconds, includeAMPM) {
        var hours = date.getHours();
        var minutes = date.getMinutes();
        var seconds = date.getSeconds();
        var ampm = "";
        
        if (!use24Hour) {
            ampm = hours >= 12 ? " PM" : " AM";
            hours = hours % 12;
            if (hours === 0) hours = 12;
        }
        
        var h = hours.toString();
        var m = minutes < 10 ? "0" + minutes : minutes.toString();
        var s = seconds < 10 ? "0" + seconds : seconds.toString();
        
        // Add leading zero for 24h format
        if (use24Hour && hours < 10) {
            h = "0" + h;
        }
        
        var result = h + ":" + m;
        if (includeSeconds) {
            result += ":" + s;
        }
        if (includeAMPM && !use24Hour) {
            result += ampm;
        }
        
        return result;
    }
    
    readonly property string time: {
        var t = currentTime;
        var fmt = use24Hour;
        return formatTimeManual(t, false, true);
    }
    
    readonly property string timeShort: {
        var t = currentTime;
        var fmt = use24Hour;
        return formatTimeManual(t, false, false);
    }
    
    readonly property string timeWithSeconds: {
        var t = currentTime;
        var fmt = use24Hour;
        return formatTimeManual(t, true, true);
    }
    
    readonly property string date: Qt.formatDate(currentTime, "dddd, MMMM d")
    readonly property string dateShort: Qt.formatDate(currentTime, "ddd, MMM d")
    
    readonly property string dateTime: {
        var ds = dateShort;
        var ts = timeShort;
        return ds + "  •  " + ts;
    }
    
    readonly property int hour: currentTime.getHours()
    readonly property string greeting: {
        if (hour < 12) return "Good Morning";
        if (hour < 17) return "Good Afternoon";
        return "Good Evening";
    }
    
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: timeService.currentTime = new Date()
    }
}