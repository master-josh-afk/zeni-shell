pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: distroService

    property string distroName: "Linux"
    property string distroId: "linux"
    property string distroVersion: ""
    property string distroLogo: "start-here"
    property string distroLogoPath: ""
    property bool loaded: false
    property bool logoLookupStarted: false

    // Distro logo fallback mapping
    readonly property var logoMap: ({
        "arch": "archlinux",
        "archlinux-logo": "archlinux",
        "ubuntu": "ubuntu",
        "debian": "debian",
        "fedora": "fedora",
        "opensuse": "opensuse",
        "manjaro": "manjaro"
    })

    // Read /etc/os-release
    Process {
        id: osReleaseReader
        running: true
        command: ["cat", "/etc/os-release"]
        property string buffer: ""

        stdout: SplitParser {
            splitMarker: "\n"
            
            onRead: data => {
                osReleaseReader.buffer += data + "\n";
            }
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0 && osReleaseReader.buffer.length > 0) {
                parseOsRelease(osReleaseReader.buffer);
            } else {
                distroService.distroName = "Linux";
                distroService.distroId = "linux";
                distroService.distroLogo = "start-here";
                distroService.loaded = true;
            }
            osReleaseReader.buffer = "";
        }
    }

    function parseOsRelease(data) {
        var lines = data.split('\n');
        var osInfo = {};

        for (var i = 0; i < lines.length; i++) {
            var line = lines[i].trim();
            if (line === "" || line.startsWith("#")) continue;

            var equalIndex = line.indexOf('=');
            if (equalIndex > 0) {
                var key = line.substring(0, equalIndex).trim();
                var value = line.substring(equalIndex + 1).trim();
                // Remove surrounding quotes
                value = value.replace(/^["']|["']$/g, '');
                osInfo[key] = value;
            }
        }

        // Extract info
        distroName = osInfo.NAME || osInfo.PRETTY_NAME || "Linux";
        distroId = (osInfo.ID || "linux").toLowerCase();
        distroVersion = osInfo.VERSION_ID || osInfo.VERSION || "";

        // Get logo - priority: LOGO field (with fallback lookup) > distroId > generic
        if (osInfo.LOGO) {
            var logoName = osInfo.LOGO;
            // Check if we have a mapping for this logo name
            if (logoMap[logoName]) {
                distroLogo = logoMap[logoName];
            } else {
                distroLogo = logoName;
            }
        } else if (logoMap[distroId]) {
            distroLogo = logoMap[distroId];
        } else {
            distroLogo = distroId || "start-here";
        }

        loaded = true;
        console.log("Distro detected:", distroName);
        startLogoLookup();
    }

    // Try to find logo file path (for direct file loading if needed)
    Process {
        id: logoPathFinder
        running: false
        
        stdout: SplitParser {
            onRead: data => {
                var path = data.trim();
                if (path !== "") {
                    distroLogoPath = "file://" + path;
                    console.log("Distro logo found:", distroLogoPath);
                    distroService.logoUpdated();
                }
            }
        }

        onExited: (exitCode, exitStatus) => {
            // Silent on failure
        }
    }

    function startLogoLookup() {
        if (logoLookupStarted && distroLogoPath !== "") {
            return;
        }

        var candidates = [];

        // Add the logo from LOGO field if available
        if (distroLogo && distroLogo !== "start-here")
            candidates.push(distroLogo);
        
        // Add the distro ID
        if (distroId && candidates.indexOf(distroId) === -1)
            candidates.push(distroId);
        
        // Add generic fallback
        candidates.push("start-here");

        var findClauses = candidates.map(function (name) {
            return "-name '*" + name + "*.svg' -o -name '*" + name + "*.png'";
        }).join(" -o ");

        var findCommand = "find /usr/share/pixmaps /usr/share/icons -type f \\( " + findClauses + " \\) -not -name '*text*' 2>/dev/null | head -n 1";

        logoLookupStarted = true;
        logoPathFinder.command = ["sh", "-c", findCommand];
        logoPathFinder.running = true;
    }

    signal logoUpdated()

    // Helper function to get logo source
    function getLogoSource() {
        // Prefer explicit file path if found (guaranteed to exist)
        if (distroLogoPath !== "") {
            return distroLogoPath;
        }

        // Fall back to icon theme
        return "image://theme/" + distroLogo;
    }

    // Get distro info as formatted string
    function getDistroInfo() {
        return distroName + (distroVersion ? " " + distroVersion : "");
    }
}