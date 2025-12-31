import QtQuick
import QtQuick.Layouts
import "../theme"
import "../../service" as Service
import "workspaces"
import "system"
import "media"
import "info"
import "modules"
import "layout"

Item {
    id: widgetLoader

    property string widgetId: ""
    property var barRef: null

    // Size based on loaded content
    implicitWidth: loader.item ? (loader.item.implicitWidth || loader.item.width || 0) : 0
    implicitHeight: 32
    height: 32

    Loader {
        id: loader
        anchors.verticalCenter: parent.verticalCenter
        active: widgetId !== ""
        asynchronous: true  // Load widgets asynchronously for better startup performance

        sourceComponent: {
            switch (widgetId) {
            case "workspaces":
                return workspacesComponent;
            case "systemMonitor":
                return systemMonitorComponent;
            case "music":
                return musicComponent;
            case "activeWindow":
                return activeWindowComponent;
            case "clock":
                return clockComponent;
            case "centerDisplay":
                return centerDisplayComponent;
            case "wifi":
                return wifiComponent;
            case "bluetooth":
                return bluetoothComponent;
            case "volume":
                return volumeComponent;
            case "battery":
                return batteryComponent;
            case "dashboard":
                return dashboardComponent;
            case "notification":
                return notificationComponent;
            case "clipboard":
                return clipboardComponent;
            case "screenRecorder":
                return screenRecordComponent;
            default:
                return null;
            }
        }
    }

    // ========================================
    // Widget Components
    // ========================================

    Component {
        id: workspacesComponent
        WorkspacesBarWidget {}
    }

    Component {
        id: systemMonitorComponent
        SystemMonitorWidget {
            includePopup: false  // Popup is managed by Bar.qml
            onClicked: {
                if (widgetLoader.barRef && typeof widgetLoader.barRef.toggleSystemMonitor === "function") {
                    widgetLoader.barRef.toggleSystemMonitor();
                }
            }
        }
    }

    Component {
        id: musicComponent
        MusicWidget {}
    }

    Component {
        id: activeWindowComponent
        ActiveWindowBarWidget {}
    }

    Component {
        id: clockComponent
        ClockBarWidget {
            isOpen: widgetLoader.barRef ? widgetLoader.barRef.calendarOpen : false
            onClicked: {
                if (widgetLoader.barRef && typeof widgetLoader.barRef.toggleCalendar === "function") {
                    widgetLoader.barRef.toggleCalendar();
                }
            }
        }
    }

    Component {
        id: centerDisplayComponent
        CenterDisplayWidget {
            isOpen: widgetLoader.barRef ? widgetLoader.barRef.calendarOpen : false
            onClicked: {
                if (widgetLoader.barRef && typeof widgetLoader.barRef.toggleCalendar === "function") {
                    widgetLoader.barRef.toggleCalendar();
                }
            }
        }
    }

    Component {
        id: wifiComponent
        WifiBarWidget {
            isOpen: widgetLoader.barRef ? widgetLoader.barRef.wifiOpen : false
            onClicked: {
                if (widgetLoader.barRef && typeof widgetLoader.barRef.toggleWifi === "function") {
                    widgetLoader.barRef.toggleWifi();
                }
            }
        }
    }

    Component {
        id: bluetoothComponent
        BluetoothBarWidget {
            isOpen: widgetLoader.barRef ? widgetLoader.barRef.bluetoothOpen : false
            onClicked: {
                if (widgetLoader.barRef && typeof widgetLoader.barRef.toggleBluetooth === "function") {
                    widgetLoader.barRef.toggleBluetooth();
                }
            }
        }
    }

    Component {
        id: volumeComponent
        VolumeBarWidget {
            isOpen: widgetLoader.barRef ? widgetLoader.barRef.volumeOpen : false
            onClicked: {
                if (widgetLoader.barRef && typeof widgetLoader.barRef.toggleVolume === "function") {
                    widgetLoader.barRef.toggleVolume();
                }
            }
        }
    }

    Component {
        id: batteryComponent
        BatteryBarWidget {
            isOpen: widgetLoader.barRef ? widgetLoader.barRef.batteryOpen : false
            onClicked: {
                if (widgetLoader.barRef && typeof widgetLoader.barRef.toggleBattery === "function") {
                    widgetLoader.barRef.toggleBattery();
                }
            }
        }
    }

    Component {
        id: dashboardComponent
        DashboardBarWidget {
            isOpen: widgetLoader.barRef ? widgetLoader.barRef.dashboardOpen : false
            onClicked: {
                if (widgetLoader.barRef && typeof widgetLoader.barRef.toggleDashboard === "function") {
                    widgetLoader.barRef.toggleDashboard();
                }
            }
        }
    }

    Component {
        id: notificationComponent
        NotificationBarWidget {
            isOpen: widgetLoader.barRef ? widgetLoader.barRef.notificationOpen : false
            onClicked: {
                if (widgetLoader.barRef && typeof widgetLoader.barRef.toggleNotification === "function") {
                    widgetLoader.barRef.toggleNotification();
                }
            }
        }
    }

    Component {
        id: clipboardComponent
        ClipboardBarWidget {
            isOpen: widgetLoader.barRef ? widgetLoader.barRef.clipboardOpen : false
            onClicked: {
                if (widgetLoader.barRef && typeof widgetLoader.barRef.toggleClipboard === "function") {
                    widgetLoader.barRef.toggleClipboard();
                }
            }
        }
    }

    Component {
        id: screenRecordComponent
        ScreenRecordBarWidget {
            onClicked: {
                if (widgetLoader.barRef && widgetLoader.barRef.screenRecorderPopup) {
                    widgetLoader.barRef.screenRecorderPopup.toggle();
                }
            }
        }
    }
}
