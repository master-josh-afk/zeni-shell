pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import ".." as Service

Singleton {
    id: root

    // List of created web apps
    property var webApps: []
    
    // Config paths
    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/zenith-shell/"
    readonly property string webAppsFile: configDir + "webapps.json"
    readonly property string desktopDir: Quickshell.env("HOME") + "/.local/share/applications/"
    
    // Browser to use for web apps (chromium-based browsers support --app mode)
    property string browser: Service.SettingsService.webAppBrowser || "chromium"
    
    // Available browsers for settings
    readonly property var availableBrowsers: [
        { id: "chromium", name: "Chromium", icon: "public" },
        { id: "google-chrome-stable", name: "Google Chrome", icon: "public" },
        { id: "brave-browser", name: "Brave", icon: "shield" },
        { id: "microsoft-edge-stable", name: "Microsoft Edge", icon: "public" },
        { id: "firefox", name: "Firefox", icon: "local_fire_department" },
        { id: "vivaldi-stable", name: "Vivaldi", icon: "public" }
    ]
    
    signal webAppCreated(string name)
    signal webAppRemoved(string name)
    signal webAppsLoaded()

    Component.onCompleted: {
        loadWebApps()
    }

    function detectBrowser() {
        // Check for browsers that support --app mode
        // Priority: chromium, google-chrome, brave, microsoft-edge, firefox
        var browsers = [
            "chromium",
            "chromium-browser", 
            "google-chrome-stable",
            "google-chrome",
            "brave-browser",
            "brave",
            "microsoft-edge-stable",
            "microsoft-edge",
            "firefox"  // Firefox doesn't support --app but we can still open URLs
        ]
        
        // For now, default to chromium - user can change in settings
        return "chromium"
    }

    function createWebApp(name, url, description, icon) {
        var appId = name.toLowerCase().replace(/[^a-z0-9]/g, "-").replace(/-+/g, "-")
        var desktopFileName = "zenith-webapp-" + appId + ".desktop"
        
        var app = {
            id: appId,
            name: name,
            url: url,
            description: description || name,
            icon: icon || "language",
            desktopFile: desktopFileName,
            createdAt: new Date().toISOString()
        }
        
        // Create .desktop file
        var desktopContent = createDesktopFile(app)
        writeDesktopFile(desktopFileName, desktopContent)
        
        // Add to list
        var apps = webApps.slice()
        apps.push(app)
        webApps = apps
        
        // Save to config
        saveWebApps()
        
        console.log("[WebAppService] Created web app:", name, "->", url)
        webAppCreated(name)
        
        return app
    }

    function createDesktopFile(app) {
        var execCommand = ""
        
        // Use --app mode for chromium-based browsers
        if (browser.indexOf("firefox") !== -1) {
            execCommand = browser + " --new-window " + app.url
        } else {
            // Chromium-based browsers support --app for PWA-like experience
            execCommand = browser + " --app=" + app.url
        }
        
        var content = "[Desktop Entry]\n"
        content += "Version=1.0\n"
        content += "Type=Application\n"
        content += "Name=" + app.name + "\n"
        content += "Comment=" + app.description + "\n"
        content += "Exec=" + execCommand + "\n"
        content += "Icon=" + getIconPath(app.icon) + "\n"
        content += "Terminal=false\n"
        content += "Categories=Network;WebApp;\n"
        content += "StartupWMClass=" + app.url.replace(/https?:\/\//, "").split("/")[0] + "\n"
        content += "X-Zenith-WebApp=true\n"
        content += "X-Zenith-WebApp-URL=" + app.url + "\n"
        
        return content
    }

    function getIconPath(iconName) {
        // If it's already a path, use it directly
        if (iconName && iconName.startsWith("/")) {
            return iconName
        }
        // Use a generic web browser icon from the system as fallback
        return "web-browser"
    }

    function writeDesktopFile(fileName, content) {
        // Use bash to write the file directly with heredoc
        var escapedContent = content.replace(/'/g, "'\\''")
        writeProcess.command = ["bash", "-c", "mkdir -p '" + desktopDir + "' && printf '%s' '" + escapedContent + "' > '" + desktopDir + fileName + "'"]
        writeProcess.running = true
    }

    Process {
        id: writeProcess
        
        onExited: function(code) {
            if (code === 0) {
                console.log("[WebAppService] Desktop file written successfully")
                // Update desktop database
                updateDesktopDatabase()
            } else {
                console.log("[WebAppService] Failed to write desktop file, exit code:", code)
            }
        }
    }

    function updateDesktopDatabase() {
        updateDbProcess.running = true
    }

    Process {
        id: updateDbProcess
        command: ["update-desktop-database", desktopDir]
        
        onExited: function(code) {
            console.log("[WebAppService] Desktop database updated")
        }
    }

    function removeWebApp(appId) {
        var apps = webApps.slice()
        var removedApp = null
        
        for (var i = 0; i < apps.length; i++) {
            if (apps[i].id === appId) {
                removedApp = apps[i]
                apps.splice(i, 1)
                break
            }
        }
        
        if (removedApp) {
            // Delete desktop file
            deleteDesktopFile(removedApp.desktopFile)
            
            webApps = apps
            saveWebApps()
            
            console.log("[WebAppService] Removed web app:", removedApp.name)
            webAppRemoved(removedApp.name)
        }
    }

    function deleteDesktopFile(fileName) {
        deleteProcess.command = ["rm", "-f", desktopDir + fileName]
        deleteProcess.running = true
    }

    Process {
        id: deleteProcess
        onExited: function(code) {
            updateDesktopDatabase()
        }
    }

    function launchWebApp(appId) {
        for (var i = 0; i < webApps.length; i++) {
            if (webApps[i].id === appId) {
                var app = webApps[i]
                var cmd = ""
                
                if (browser.indexOf("firefox") !== -1) {
                    cmd = browser + " --new-window '" + app.url + "'"
                } else {
                    cmd = browser + " --app='" + app.url + "'"
                }
                
                Quickshell.execDetached(["bash", "-c", cmd])
                console.log("[WebAppService] Launching:", app.name)
                return
            }
        }
    }

    function saveWebApps() {
        var json = JSON.stringify(webApps, null, 2)
        var escapedJson = json.replace(/'/g, "'\\''")
        saveProcess.command = ["bash", "-c", "mkdir -p '" + configDir + "' && printf '%s' '" + escapedJson + "' > '" + webAppsFile + "'"]
        saveProcess.running = true
    }

    Process {
        id: saveProcess
        
        onExited: function(code) {
            if (code === 0) {
                console.log("[WebAppService] Web apps saved")
            }
        }
    }

    function loadWebApps() {
        loadFileView.path = webAppsFile
    }

    FileView {
        id: loadFileView
        path: ""
        watchChanges: false
        
        onLoaded: {
            try {
                var data = JSON.parse(text())
                if (Array.isArray(data)) {
                    root.webApps = data
                    console.log("[WebAppService] Loaded", data.length, "web apps")
                }
            } catch (e) {
                console.log("[WebAppService] Failed to parse web apps:", e)
                root.webApps = []
            }
            root.webAppsLoaded()
        }
        
        onLoadFailed: function(error) {
            console.log("[WebAppService] No web apps file found, starting fresh")
            root.webApps = []
            root.webAppsLoaded()
        }
    }

    function getWebApp(appId) {
        for (var i = 0; i < webApps.length; i++) {
            if (webApps[i].id === appId) {
                return webApps[i]
            }
        }
        return null
    }

    function setBrowser(browserCmd) {
        browser = browserCmd
        console.log("[WebAppService] Browser set to:", browserCmd)
    }
}
