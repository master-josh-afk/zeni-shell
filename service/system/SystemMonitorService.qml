pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// System Monitor Service for CPU and RAM tracking
Singleton {
    id: root

    // ========================================
    // Properties
    // ========================================
    property int cpuUsage: 0           // CPU usage percentage (0-100)
    property int ramUsage: 0           // RAM usage percentage (0-100)
    property int ramUsedGB: 0          // RAM used in GB
    property int ramTotalGB: 0         // Total RAM in GB
    property int temperature: 0        // CPU temperature (if available)
    property bool hasTemperature: false

    // Top processes when load is high
    property var topCpuProcesses: []   // Array of {name, cpu, pid}
    property var topRamProcesses: []   // Array of {name, ram, pid}
    property bool isHighLoad: cpuUsage >= 70 || ramUsage >= 80
    property bool hasTopProcesses: topCpuProcesses.length > 0 || topRamProcesses.length > 0

    // ========================================
    // Initialization
    // ========================================
    Component.onCompleted: {
        console.log("System Monitor: Service started");
        refresh();
    }

    // Visibility control for smart polling
    property bool monitorVisible: false  // Set this to true when popup/widget is visible
    
    // ========================================
    // Update Timer (Smart Polling)
    // ========================================
    Timer {
        interval: monitorVisible ? 2000 : 5000  // 2s when visible, 5s when hidden
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    // ========================================
    // CPU Usage Process
    // ========================================
    Process {
        id: cpuProcess
        running: false
        // Calculate CPU usage using /proc/stat delta for accuracy
        // sums: user(2)+nice(3)+system(4)+idle(5)+iowait(6)+irq(7)+softirq(8)+steal(9)+guest(10)
        // idle: idle(5)+iowait(6)
        command: ["sh", "-c", "(grep '^cpu ' /proc/stat; sleep 0.5; grep '^cpu ' /proc/stat) | awk '{t=$2+$3+$4+$5+$6+$7+$8+$9+$10; i=$5+$6; if(NR==1){t1=t; i1=i} else {dt=t-t1; di=i-i1; if(dt>0) printf(\"%.0f\", 100*(dt-di)/dt)}}'"]

        stdout: SplitParser {
            onRead: data => {
                const usage = parseFloat(data.trim());
                if (!isNaN(usage)) {
                    root.cpuUsage = Math.round(Math.min(100, Math.max(0, usage)));
                }
            }
        }
    }

    // ========================================
    // RAM Usage Process
    // ========================================
    Process {
        id: ramProcess
        running: false
        // Calculate RAM usage (subtract shared for accuracy closer to btop)
        command: ["sh", "-c", "LC_ALL=C free -m | awk 'NR==2{used=$3-$5; printf \"%.0f %.0f %.0f\", used, $2, (used/$2)*100}'"]

        stdout: SplitParser {
            onRead: data => {
                const parts = data.trim().split(" ");
                if (parts.length >= 3) {
                    const usedMB = parseInt(parts[0]) || 0;
                    const totalMB = parseInt(parts[1]) || 0;
                    const percent = parseFloat(parts[2]) || 0;

                    root.ramUsedGB = Math.round(usedMB / 1024);
                    root.ramTotalGB = Math.round(totalMB / 1024);
                    root.ramUsage = Math.round(Math.min(100, Math.max(0, percent)));
                }
            }
        }
    }

    // ========================================
    // Temperature Process (optional)
    // ========================================
    Process {
        id: tempProcess
        running: false
        // Try to read from sensors or thermal zone
        command: ["sh", "-c", "sensors 2>/dev/null | grep -E 'Core 0|Package id 0' | head -1 | awk '{print $3}' | tr -d '+°C' || cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null | awk '{print $1/1000}'"]

        stdout: SplitParser {
            onRead: data => {
                const temp = parseFloat(data.trim());
                if (!isNaN(temp) && temp > 0) {
                    root.temperature = Math.round(temp);
                    root.hasTemperature = true;
                } else {
                    root.hasTemperature = false;
                }
            }
        }

        onExited: function (exitCode) {
            if (exitCode !== 0) {
                root.hasTemperature = false;
            }
        }
    }

    // ========================================
    // Top CPU Processes
    // ========================================
    Process {
        id: topCpuProcess
        running: false
        // Get top 5 CPU consuming processes using top (instantaneous usage)
        command: ["sh", "-c", "LC_ALL=C top -b -n 2 -d 0.5 -w 512 | awk '/PID/{flag++} flag==2 && $1 ~ /^[0-9]+$/ {printf \"%s|%s|%s\\n\", $1, $9, $12; count++; if(count==5) exit}'"]

        property string output: ""

        stdout: SplitParser {
            onRead: data => {
                topCpuProcess.output += data + "\n";
            }
        }

        onExited: function (exitCode) {
            if (exitCode === 0) {
                var processes = [];
                var lines = topCpuProcess.output.trim().split("\n");
                for (var i = 0; i < lines.length; i++) {
                    var parts = lines[i].split("|");
                    if (parts.length >= 3) {
                        var cpu = parseFloat(parts[1]);
                        if (cpu > 0.5) {  // Only show processes using more than 0.5% CPU
                            processes.push({
                                pid: parts[0],
                                cpu: cpu.toFixed(1),
                                name: parts[2]
                            });
                        }
                    }
                }
                root.topCpuProcesses = processes.slice(0, 5);
            }
            topCpuProcess.output = "";
        }
    }

    // ========================================
    // Top RAM Processes
    // ========================================
    Process {
        id: topRamProcess
        running: false
        // Get top 5 RAM consuming processes
        command: ["sh", "-c", "ps -eo pid,pmem,comm --sort=-pmem | head -6 | tail -5 | awk '{printf \"%s|%.1f|%s\\n\", $1, $2, $3}'"]

        property string output: ""

        stdout: SplitParser {
            onRead: data => {
                topRamProcess.output += data + "\n";
            }
        }

        onExited: function (exitCode) {
            if (exitCode === 0) {
                var processes = [];
                var lines = topRamProcess.output.trim().split("\n");
                for (var i = 0; i < lines.length; i++) {
                    var parts = lines[i].split("|");
                    if (parts.length >= 3) {
                        var ram = parseFloat(parts[1]);
                        if (ram > 0.5) {  // Only show processes using more than 0.5% RAM
                            processes.push({
                                pid: parts[0],
                                ram: ram.toFixed(1),
                                name: parts[2]
                            });
                        }
                    }
                }
                root.topRamProcesses = processes.slice(0, 5);
            }
            topRamProcess.output = "";
        }
    }

    // ========================================
    // Public Functions
    // ========================================
    function refresh() {
        cpuProcess.running = true;
        ramProcess.running = true;
        tempProcess.running = true;
        
        // Only fetch top processes when load is high (to save resources)
        if (isHighLoad) {
            topCpuProcess.running = true;
            topRamProcess.running = true;
        }
    }

    // Force refresh top processes
    function refreshTopProcesses() {
        topCpuProcess.running = true;
        topRamProcess.running = true;
    }

    // Helper to get color based on usage
    function getUsageColor(usage) {
        if (usage >= 90)
            return "#f87171";      // Red - Critical
        if (usage >= 75)
            return "#fb923c";      // Orange - High
        if (usage >= 50)
            return "#fbbf24";      // Yellow - Medium
        return "#4ade80";                        // Green - Low
    }

    // Helper to get status text
    function getStatusText() {
        return cpuUsage + "% • " + ramUsedGB + "GB";
    }
}
