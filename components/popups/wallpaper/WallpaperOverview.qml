import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

import "../../theme"
import "../../../service" as Service

// Wallpaper Overview - Blurred wallpaper background for Niri overview
// Requires this layer-rule in your Niri config:
//   layer-rule {
//       match namespace="^zenith-overview*"
//       place-within-backdrop true
//   }
Loader {
    id: root

    // Only load when using Niri and overview feature is enabled
    active: Service.CompositorService.isNiri && Service.SettingsService.wallpaperOverviewEnabled

    sourceComponent: Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: panelWindow

            required property ShellScreen modelData
            property string wallpaper: ""

            Component.onCompleted: {
                setWallpaperInitial();
            }

            Component.onDestruction: {
                bgImage.layer.enabled = false;
                bgImage.source = "";
            }

            Connections {
                target: Service.WallpaperService
                function onWallpaperPathChanged() {
                    wallpaper = Service.WallpaperService.wallpaperPath;
                }
            }

            function setWallpaperInitial() {
                const wallpaperPath = Service.WallpaperService.wallpaperPath;
                if (wallpaperPath && wallpaperPath !== wallpaper) {
                    wallpaper = wallpaperPath;
                }
            }

            visible: true
            color: "transparent"
            screen: modelData

            // Use Background layer - Niri's layer-rule will place it in backdrop
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "zenith-overview-" + (screen?.name || "unknown")

            anchors {
                top: true
                bottom: true
                right: true
                left: true
            }

            Image {
                id: bgImage
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                source: wallpaper ? "file://" + wallpaper : ""
                smooth: true
                mipmap: false
                cache: false
                asynchronous: true
                sourceSize: Qt.size(1280, 720)

                layer.enabled: true
                layer.smooth: false
                layer.effect: MultiEffect {
                    blurEnabled: true
                    blur: 1.0
                    blurMax: 32
                }

                // Dark overlay
                Rectangle {
                    anchors.fill: parent
                    color: Service.SettingsService.theme === "light" ? M3Theme.m3OnSurface : M3Theme.m3Surface
                    opacity: 0.7
                }
            }
        }
    }
}
