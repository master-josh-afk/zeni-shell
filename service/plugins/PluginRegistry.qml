pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    // Config paths
    readonly property string configDir: StandardPaths.writableLocation(StandardPaths.ConfigLocation) + "/quickshell/shell/"
    readonly property string pluginsDir: configDir + "plugins"
    readonly property string pluginsFile: configDir + "plugins.json"

    // Signals
    signal pluginsChanged

    // In-memory plugin cache (populated by scanning disk)
    property var installedPlugins: ({})
    property var pluginStates: ({})
    property var pluginLoadVersions: ({})

    // Track async loading
    property int pendingManifests: 0

    // File storage
    property FileView pluginsFileView: FileView {
        id: pluginsFileView
        path: root.pluginsFile

        adapter: JsonAdapter {
            id: adapter
            property int version: 1
            property var states: ({})
        }

        onLoaded: {
            console.log("[PluginRegistry] Loaded plugin states from:", path)
            root.pluginStates = adapter.states || {}
            root.scanPluginFolder()
        }

        onLoadFailed: function(error) {
            console.warn("[PluginRegistry] Failed to load plugins.json:", error)
            root.pluginStates = {}
            root.scanPluginFolder()
        }
    }

    Component.onCompleted: {
        ensurePluginsDirectory()
        ensurePluginsFile()
    }

    function init() {
        console.log("[PluginRegistry] Initialized")
    }

    function ensurePluginsDirectory() {
        var cmd = ["mkdir", "-p", root.pluginsDir]
        var proc = mkdirComponent.createObject(root, { command: cmd })
        proc.exited.connect(function(code) {
            if (code === 0) console.log("[PluginRegistry] Plugins directory ensured")
            proc.destroy()
        })
        proc.running = true
    }

    function ensurePluginsFile() {
        var cmd = ["sh", "-c", "test -f '" + root.pluginsFile + "' || echo '{"version":1,"states":{}}' > '" + root.pluginsFile + "'"]
        var proc = processComponent.createObject(root, { command: cmd })
        proc.exited.connect(function(code) {
            if (code === 0) console.log("[PluginRegistry] Plugins file ensured")
            proc.destroy()
        })
        proc.running = true
    }

    function scanPluginFolder() {
        console.log("[PluginRegistry] Scanning plugin folder:", root.pluginsDir)
        var cmd = ["sh", "-c", "ls -1 '" + root.pluginsDir + "' 2>/dev/null || true"]
        var proc = collectorProcessComponent.createObject(root, { command: cmd })
        proc.exited.connect(function(code) {
            var output = String(proc.stdout.text || "").trim()
            var dirs = output.split('
').filter(function(d) { return d.length > 0 })
            
            if (dirs.length === 0) {
                console.log("[PluginRegistry] No plugins found")
                root.pluginsChanged()
            } else {
                root.pendingManifests = dirs.length
                for (var i = 0; i < dirs.length; i++) {
                    loadPluginManifest(dirs[i])
                }
            }
            proc.destroy()
        })
        proc.running = true
    }

    function loadPluginManifest(pluginId) {
        var manifestPath = root.pluginsDir + "/" + pluginId + "/manifest.json"
        var cmd = ["cat", manifestPath]
        var proc = collectorProcessComponent.createObject(root, { command: cmd, pluginIdProp: pluginId })
        proc.exited.connect(function(code) {
            var output = String(proc.stdout.text || "")
            if (code === 0 && output) {
                try {
                    var manifest = JSON.parse(output)
                    var validation = validateManifest(manifest)
                    if (validation.valid) {
                        root.installedPlugins[proc.pluginIdProp] = manifest
                        console.log("[PluginRegistry] Loaded plugin:", proc.pluginIdProp, "-", manifest.name)
                        if (!root.pluginStates[proc.pluginIdProp]) {
                            root.pluginStates[proc.pluginIdProp] = { enabled: false }
                        }
                    } else {
                        console.error("[PluginRegistry] Invalid manifest for", proc.pluginIdProp, validation.error)
                    }
                } catch (e) {
                    console.error("[PluginRegistry] Failed to parse manifest for", proc.pluginIdProp, e)
                }
            }

            root.pendingManifests--
            if (root.pendingManifests === 0) {
                console.log("[PluginRegistry] All manifests loaded. Total:", Object.keys(root.installedPlugins).length)
                root.pluginsChanged()
            }
            proc.destroy()
        })
        proc.running = true
    }

    function save() {
        adapter.states = root.pluginStates
        Qt.callLater(function() {
            pluginsFileView.writeAdapter()
            console.log("[PluginRegistry] Plugin states saved")
        })
    }

    function setPluginEnabled(pluginId, enabled) {
        if (!root.installedPlugins[pluginId]) {
            console.warn("[PluginRegistry] Cannot set state for non-existent plugin:", pluginId)
            return
        }
        if (!root.pluginStates[pluginId]) {
            root.pluginStates[pluginId] = { enabled: enabled }
        } else {
            root.pluginStates[pluginId].enabled = enabled
        }
        save()
        root.pluginsChanged()
    }

    function isPluginEnabled(pluginId) {
        return root.pluginStates[pluginId] ? root.pluginStates[pluginId].enabled : false
    }

    function isPluginInstalled(pluginId) {
        return pluginId in root.installedPlugins
    }

    function getPluginManifest(pluginId) {
        return root.installedPlugins[pluginId] || null
    }

    function getAllInstalledPluginIds() {
        return Object.keys(root.installedPlugins)
    }

    function getEnabledPluginIds() {
        return Object.keys(root.pluginStates).filter(function(id) {
            return root.pluginStates[id].enabled === true && root.installedPlugins[id]
        })
    }

    function registerPlugin(manifest) {
        var pluginId = manifest.id
        root.installedPlugins[pluginId] = manifest
        if (!root.pluginStates[pluginId]) {
            root.pluginStates[pluginId] = { enabled: false }
        }
        save()
        root.pluginsChanged()
    }

    function unregisterPlugin(pluginId) {
        delete root.pluginStates[pluginId]
        delete root.installedPlugins[pluginId]
        save()
        root.pluginsChanged()
    }

    function incrementPluginLoadVersion(pluginId) {
        var versions = Object.assign({}, root.pluginLoadVersions)
        versions[pluginId] = (versions[pluginId] || 0) + 1
        root.pluginLoadVersions = versions
        return versions[pluginId]
    }

    function getPluginDir(pluginId) {
        return root.pluginsDir + "/" + pluginId
    }

    function getPluginSettingsFile(pluginId) {
        return getPluginDir(pluginId) + "/settings.json"
    }

    function validateManifest(manifest) {
        if (!manifest) return { valid: false, error: "Manifest is null" }
        var required = ["id", "name", "version", "author", "description"]
        for (var i = 0; i < required.length; i++) {
            if (!manifest[required[i]]) {
                return { valid: false, error: "Missing: " + required[i] }
            }
        }
        if (!manifest.entryPoints) return { valid: false, error: "Missing entryPoints" }
        var versionRegex = /^\d+\.\d+\.\d+$/
        if (!versionRegex.test(manifest.version)) {
            return { valid: false, error: "Invalid version format" }
        }
        return { valid: true, error: null }
    }

    // Component factories for Process objects
    Component {
        id: mkdirComponent
        Process {}
    }

    Component {
        id: processComponent
        Process {}
    }

    Component {
        id: collectorProcessComponent
        Process {
            property string pluginIdProp: ""
            stdout: StdioCollector {}
        }
    }
}
