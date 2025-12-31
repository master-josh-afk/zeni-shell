pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import ".." as Service

QtObject {
    id: root

    // Signals
    signal pluginLoaded(string pluginId)
    signal pluginUnloaded(string pluginId)
    signal pluginEnabled(string pluginId)
    signal pluginDisabled(string pluginId)
    signal pluginReloaded(string pluginId)
    signal allPluginsLoaded
    signal pluginLoadError(string pluginId, string entryPoint, string error)

    // Loaded plugin instances
    property var loadedPlugins: ({})  // { pluginId: { barWidget, mainInstance, api, manifest } }

    // Plugin load errors
    property var pluginErrors: ({})  // { pluginId: { error, entryPoint, timestamp } }

    // Hot reload support
    property var pluginFileWatchers: ({})
    property bool hotReloadEnabled: false

    property bool initialized: false
    property bool pluginsFullyLoaded: false

    // Plugin container from shell.qml (for placing Main instances)
    property var pluginContainer: null

    // Screen detector reference
    property var screenDetector: null

    // Track if we need to initialize once container is ready
    property bool needsInit: false

    onPluginContainerChanged: {
        if (root.pluginContainer && root.needsInit) {
            console.log("[PluginService] Plugin container now available, initializing")
            root.needsInit = false
            root.init()
        }
    }

    // Listen for PluginRegistry to finish loading
    Connections {
        target: PluginRegistry

        function onPluginsChanged() {
            if (!root.initialized) {
                if (root.pluginContainer) {
                    root.init()
                } else {
                    console.log("[PluginService] Deferring init until container is ready")
                    root.needsInit = true
                }
            }
        }
    }

    function init() {
        if (root.initialized) {
            console.log("[PluginService] Already initialized, skipping")
            return
        }

        console.log("[PluginService] Initializing plugin system")
        root.initialized = true

        // Load all enabled plugins
        var enabledIds = PluginRegistry.getEnabledPluginIds()
        console.log("[PluginService] Found", enabledIds.length, "enabled plugins")

        for (var i = 0; i < enabledIds.length; i++) {
            var manifest = PluginRegistry.getPluginManifest(enabledIds[i])
            if (manifest) {
                loadPlugin(enabledIds[i])
            } else {
                console.warn("[PluginService] Plugin", enabledIds[i], "is enabled but not found")
                var widgetId = "plugin:" + enabledIds[i]
                Service.BarWidgetRegistry.unregisterPluginWidget(enabledIds[i])
                PluginRegistry.unregisterPlugin(enabledIds[i])
            }
        }

        root.pluginsFullyLoaded = true
        console.log("[PluginService] All plugins loaded")
        root.allPluginsLoaded()
    }

    function enablePlugin(pluginId) {
        if (!PluginRegistry.isPluginInstalled(pluginId)) {
            console.error("[PluginService] Cannot enable: plugin not installed:", pluginId)
            return false
        }

        PluginRegistry.setPluginEnabled(pluginId, true)
        loadPlugin(pluginId)

        // Add widget to bar if the plugin provides one
        var manifest = PluginRegistry.getPluginManifest(pluginId)
        if (manifest && manifest.entryPoints && manifest.entryPoints.barWidget) {
            addWidgetToBar("plugin:" + pluginId)
        }

        root.pluginEnabled(pluginId)
        return true
    }

    function disablePlugin(pluginId) {
        if (!PluginRegistry.isPluginInstalled(pluginId)) {
            console.error("[PluginService] Cannot disable: plugin not installed:", pluginId)
            return false
        }

        // Remove widget from bar
        removeWidgetFromBar("plugin:" + pluginId)

        unloadPlugin(pluginId)
        PluginRegistry.setPluginEnabled(pluginId, false)

        root.pluginDisabled(pluginId)
        return true
    }

    function addWidgetToBar(widgetId) {
        // Add to bar settings (right section by default)
        var sections = Service.SettingsService.barSections
        if (sections && sections.right) {
            if (sections.right.indexOf(widgetId) === -1) {
                sections.right.push(widgetId)
                Service.SettingsService.barSections = sections
                console.log("[PluginService] Added widget to bar:", widgetId)
            }
        }
    }

    function removeWidgetFromBar(widgetId) {
        var sections = Service.SettingsService.barSections
        if (!sections) return

        var sectionNames = ["left", "center", "right"]
        for (var i = 0; i < sectionNames.length; i++) {
            var section = sections[sectionNames[i]]
            if (section) {
                var idx = section.indexOf(widgetId)
                if (idx !== -1) {
                    section.splice(idx, 1)
                    Service.SettingsService.barSections = sections
                    console.log("[PluginService] Removed widget from bar:", widgetId)
                    return
                }
            }
        }
    }

    function loadPlugin(pluginId) {
        if (root.loadedPlugins[pluginId]) {
            console.warn("[PluginService] Plugin already loaded:", pluginId)
            return
        }

        var manifest = PluginRegistry.getPluginManifest(pluginId)
        if (!manifest) {
            console.error("[PluginService] Cannot load: manifest not found for:", pluginId)
            return
        }

        var pluginDir = PluginRegistry.getPluginDir(pluginId)
        console.log("[PluginService] Loading plugin:", pluginId)

        // Create plugin API object
        var pluginApi = createPluginAPI(pluginId, manifest)

        // Initialize plugin entry
        root.loadedPlugins[pluginId] = {
            barWidget: null,
            mainInstance: null,
            api: pluginApi,
            manifest: manifest
        }

        // Clear any previous errors
        clearPluginError(pluginId)

        // Load Main.qml entry point if it exists
        if (manifest.entryPoints && manifest.entryPoints.main) {
            var mainPath = pluginDir + "/" + manifest.entryPoints.main
            var loadVersion = PluginRegistry.pluginLoadVersions[pluginId] || 0
            var mainComponent = Qt.createComponent("file://" + mainPath + "?v=" + loadVersion)

            if (mainComponent.status === Component.Ready) {
                if (!root.pluginContainer) {
                    console.error("[PluginService] Plugin container not set")
                    return
                }

                var mainInstance = mainComponent.createObject(root.pluginContainer)
                if (mainInstance) {
                    if (mainInstance.hasOwnProperty('pluginApi')) {
                        mainInstance.pluginApi = pluginApi
                    }
                    root.loadedPlugins[pluginId].mainInstance = mainInstance
                    pluginApi.mainInstance = mainInstance
                    console.log("[PluginService] Loaded Main.qml for:", pluginId)
                } else {
                    recordPluginError(pluginId, "main", "Failed to instantiate Main.qml")
                }
            } else if (mainComponent.status === Component.Error) {
                recordPluginError(pluginId, "main", mainComponent.errorString())
            }
        }

        // Load bar widget component if provided
        if (manifest.entryPoints && manifest.entryPoints.barWidget) {
            var widgetPath = pluginDir + "/" + manifest.entryPoints.barWidget
            var widgetLoadVersion = PluginRegistry.pluginLoadVersions[pluginId] || 0
            var widgetComponent = Qt.createComponent("file://" + widgetPath + "?v=" + widgetLoadVersion)

            if (widgetComponent.status === Component.Ready) {
                root.loadedPlugins[pluginId].barWidget = widgetComponent
                pluginApi.barWidget = widgetComponent

                // Register with BarWidgetRegistry
                Service.BarWidgetRegistry.registerPluginWidget(pluginId, widgetComponent, manifest.metadata || {})
                console.log("[PluginService] Loaded bar widget for:", pluginId)
            } else if (widgetComponent.status === Component.Error) {
                recordPluginError(pluginId, "barWidget", widgetComponent.errorString())
            }
        }

        console.log("[PluginService] Plugin loaded:", pluginId)
        root.pluginLoaded(pluginId)

        // Set up hot reload watcher if enabled
        if (root.hotReloadEnabled) {
            setupPluginFileWatcher(pluginId)
        }
    }

    function unloadPlugin(pluginId, preserveSettings) {
        var plugin = root.loadedPlugins[pluginId]
        if (!plugin) {
            console.warn("[PluginService] Plugin not loaded:", pluginId)
            return
        }

        console.log("[PluginService] Unloading plugin:", pluginId)

        // Remove hot reload watcher
        removePluginFileWatcher(pluginId)

        // Unregister from BarWidgetRegistry
        if (plugin.manifest.entryPoints && plugin.manifest.entryPoints.barWidget) {
            Service.BarWidgetRegistry.unregisterPluginWidget(pluginId)
        }

        // Destroy Main instance if any
        if (plugin.mainInstance) {
            plugin.mainInstance.destroy()
        }

        delete root.loadedPlugins[pluginId]
        root.pluginUnloaded(pluginId)
        console.log("[PluginService] Unloaded plugin:", pluginId)
    }

    function createPluginAPI(pluginId, manifest) {
        var pluginDir = PluginRegistry.getPluginDir(pluginId)
        var settingsFile = PluginRegistry.getPluginSettingsFile(pluginId)

        var api = apiComponent.createObject(root)
        api.pluginId = pluginId
        api.pluginDir = pluginDir
        api.manifest = manifest

        // Load plugin settings
        loadPluginSettings(pluginId, function(settings) {
            api.pluginSettings = settings
        })

        // Bind save function
        api.saveSettings = function() {
            savePluginSettings(pluginId, api.pluginSettings)
            api.pluginSettings = Object.assign({}, api.pluginSettings)
        }

        // Bind screen detection function
        api.withCurrentScreen = function(callback) {
            if (!root.screenDetector) {
                console.warn("[PluginAPI] Screen detector not available")
                callback(Quickshell.screens[0])
                return
            }
            root.screenDetector.withCurrentScreen(callback)
        }

        return api
    }

    function loadPluginSettings(pluginId, callback) {
        var settingsFile = PluginRegistry.getPluginSettingsFile(pluginId)
        var cmd = ["cat", settingsFile]
        var proc = collectorProcessComponent.createObject(root, { command: cmd })
        proc.exited.connect(function(code) {
            if (code === 0) {
                try {
                    var settings = JSON.parse(proc.stdout.text)
                    callback(settings)
                } catch (e) {
                    console.warn("[PluginService] Failed to parse settings for", pluginId)
                    callback({})
                }
            } else {
                callback({})
            }
            proc.destroy()
        })
        proc.running = true
    }

    function savePluginSettings(pluginId, settings) {
        var settingsFile = PluginRegistry.getPluginSettingsFile(pluginId)
        var settingsJson = JSON.stringify(settings, null, 2)
        var cmd = ["sh", "-c", "echo '" + settingsJson.replace(/'/g, "'\\''") + "' > '" + settingsFile + "'"]
        var proc = processComponent.createObject(root, { command: cmd })
        proc.exited.connect(function(code) {
            if (code === 0) {
                console.log("[PluginService] Settings saved for:", pluginId)
            } else {
                console.error("[PluginService] Failed to save settings for:", pluginId)
            }
            proc.destroy()
        })
        proc.running = true
    }

    function recordPluginError(pluginId, entryPoint, error) {
        root.pluginErrors[pluginId] = {
            error: error,
            entryPoint: entryPoint,
            timestamp: new Date()
        }
        console.error("[PluginService] Error loading", entryPoint, "for", pluginId + ":", error)
        root.pluginLoadError(pluginId, entryPoint, error)
    }

    function clearPluginError(pluginId) {
        delete root.pluginErrors[pluginId]
    }

    function getPluginError(pluginId) {
        return root.pluginErrors[pluginId] || null
    }

    function hasPluginError(pluginId) {
        return pluginId in root.pluginErrors
    }

    function getPluginAPI(pluginId) {
        var plugin = root.loadedPlugins[pluginId]
        return plugin ? plugin.api : null
    }

    function isPluginLoaded(pluginId) {
        return pluginId in root.loadedPlugins
    }

    function setupPluginFileWatcher(pluginId) {
        // Hot reload implementation placeholder
        console.log("[PluginService] Hot reload watcher setup for:", pluginId)
    }

    function removePluginFileWatcher(pluginId) {
        if (root.pluginFileWatchers[pluginId]) {
            root.pluginFileWatchers[pluginId].destroy()
            delete root.pluginFileWatchers[pluginId]
        }
    }

    function reloadPlugin(pluginId) {
        console.log("[PluginService] Reloading plugin:", pluginId)
        PluginRegistry.incrementPluginLoadVersion(pluginId)
        unloadPlugin(pluginId, true)
        loadPlugin(pluginId)
        root.pluginReloaded(pluginId)
    }

    function setHotReloadEnabled(enabled) {
        root.hotReloadEnabled = enabled
        if (enabled) {
            var pluginIds = Object.keys(root.loadedPlugins)
            for (var i = 0; i < pluginIds.length; i++) {
                setupPluginFileWatcher(pluginIds[i])
            }
        } else {
            var ids = Object.keys(root.pluginFileWatchers)
            for (var j = 0; j < ids.length; j++) {
                removePluginFileWatcher(ids[j])
            }
        }
    }

    // Component for plugin API object
    Component {
        id: apiComponent
        QtObject {
            property string pluginId: ""
            property string pluginDir: ""
            property var pluginSettings: ({})
            property var manifest: ({})
            property var mainInstance: null
            property var barWidget: null
            property var saveSettings: null
            property var withCurrentScreen: null
        }
    }

    // Process components
    Component {
        id: processComponent
        Process {}
    }

    Component {
        id: collectorProcessComponent
        Process {
            stdout: StdioCollector {}
        }
    }
}
