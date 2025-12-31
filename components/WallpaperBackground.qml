import QtQuick
import Quickshell
import Quickshell.Wayland
import "../service" as Service

Variants {
    id: backgroundVariants
    model: Quickshell.screens

    delegate: PanelWindow {
        id: root

        required property ShellScreen modelData

        // Internal state management
        property string transitionType: "fade"
        property real transitionProgress: 0

        readonly property real edgeSmoothness: 0.3
        readonly property var allTransitions: ["fade", "disc", "wipe", "stripes"]
        readonly property bool transitioning: transitionAnimation.running

        // Wipe direction: 0=left, 1=right, 2=up, 3=down
        property real wipeDirection: 0

        // Disc
        property real discCenterX: 0.5
        property real discCenterY: 0.5

        // Stripe
        property real stripesCount: 16
        property real stripesAngle: 0

        // Used to debounce wallpaper changes
        property string futureWallpaper: ""

        // Fillmode: 0=center, 1=crop, 2=fit, 3=stretch
        property real fillMode: 1.0

        Component.onCompleted: {
            // Set initial wallpaper
            var path = Service.WallpaperService.wallpaperPath;
            if (path && path !== "") {
                futureWallpaper = path;
                setWallpaperImmediate(path);
            }
        }

        // Watch for wallpaper changes
        Connections {
            target: Service.WallpaperService
            function onWallpaperPathChanged() {
                var path = Service.WallpaperService.wallpaperPath;
                if (path && path !== "" && path !== currentWallpaper.source.toString().replace("file://", "")) {
                    futureWallpaper = path;
                    debounceTimer.restart();
                }
            }
        }

        color: "black"
        screen: modelData
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "zenith-wallpaper-" + (screen?.name || "unknown")

        anchors {
            bottom: true
            top: true
            right: true
            left: true
        }

        exclusionMode: ExclusionMode.Ignore

        Timer {
            id: debounceTimer
            interval: 333
            running: false
            repeat: false
            onTriggered: changeWallpaper()
        }

        Image {
            id: currentWallpaper
            source: ""
            smooth: true
            mipmap: false
            visible: false
            cache: false
            asynchronous: true
        }

        Image {
            id: nextWallpaper
            property bool pendingTransition: false
            source: ""
            smooth: true
            mipmap: false
            visible: false
            cache: false
            asynchronous: true

            onStatusChanged: {
                if (status === Image.Ready && pendingTransition) {
                    pendingTransition = false;
                    currentWallpaper.asynchronous = false;
                    transitionAnimation.start();
                }
            }
        }

        // Dynamic shader loader
        Loader {
            id: shaderLoader
            anchors.fill: parent
            active: true

            sourceComponent: {
                switch (transitionType) {
                case "wipe":
                    return wipeShaderComponent;
                case "disc":
                    return discShaderComponent;
                case "stripes":
                    return stripesShaderComponent;
                case "fade":
                case "none":
                default:
                    return fadeShaderComponent;
                }
            }
        }

        // Fade transition shader
        Component {
            id: fadeShaderComponent
            ShaderEffect {
                anchors.fill: parent

                property variant source1: currentWallpaper
                property variant source2: nextWallpaper
                property real progress: root.transitionProgress
                property real fillMode: root.fillMode
                property real imageWidth1: source1.sourceSize.width
                property real imageHeight1: source1.sourceSize.height
                property real imageWidth2: source2.sourceSize.width
                property real imageHeight2: source2.sourceSize.height
                property real screenWidth: width
                property real screenHeight: height

                fragmentShader: Qt.resolvedUrl("../Shaders/qsb/wp_fade.frag.qsb")
            }
        }

        // Wipe transition shader
        Component {
            id: wipeShaderComponent
            ShaderEffect {
                anchors.fill: parent

                property variant source1: currentWallpaper
                property variant source2: nextWallpaper
                property real progress: root.transitionProgress
                property real smoothness: root.edgeSmoothness
                property real direction: root.wipeDirection
                property real fillMode: root.fillMode
                property real imageWidth1: source1.sourceSize.width
                property real imageHeight1: source1.sourceSize.height
                property real imageWidth2: source2.sourceSize.width
                property real imageHeight2: source2.sourceSize.height
                property real screenWidth: width
                property real screenHeight: height

                fragmentShader: Qt.resolvedUrl("../Shaders/qsb/wp_wipe.frag.qsb")
            }
        }

        // Disc reveal transition shader
        Component {
            id: discShaderComponent
            ShaderEffect {
                anchors.fill: parent

                property variant source1: currentWallpaper
                property variant source2: nextWallpaper
                property real progress: root.transitionProgress
                property real smoothness: root.edgeSmoothness
                property real aspectRatio: root.width / root.height
                property real centerX: root.discCenterX
                property real centerY: root.discCenterY
                property real fillMode: root.fillMode
                property real imageWidth1: source1.sourceSize.width
                property real imageHeight1: source1.sourceSize.height
                property real imageWidth2: source2.sourceSize.width
                property real imageHeight2: source2.sourceSize.height
                property real screenWidth: width
                property real screenHeight: height

                fragmentShader: Qt.resolvedUrl("../Shaders/qsb/wp_disc.frag.qsb")
            }
        }

        // Stripes transition shader
        Component {
            id: stripesShaderComponent
            ShaderEffect {
                anchors.fill: parent

                property variant source1: currentWallpaper
                property variant source2: nextWallpaper
                property real progress: root.transitionProgress
                property real smoothness: root.edgeSmoothness
                property real aspectRatio: root.width / root.height
                property real stripeCount: root.stripesCount
                property real angle: root.stripesAngle
                property real fillMode: root.fillMode
                property real imageWidth1: source1.sourceSize.width
                property real imageHeight1: source1.sourceSize.height
                property real imageWidth2: source2.sourceSize.width
                property real imageHeight2: source2.sourceSize.height
                property real screenWidth: width
                property real screenHeight: height

                fragmentShader: Qt.resolvedUrl("../Shaders/qsb/wp_stripes.frag.qsb")
            }
        }

        // Animation for the transition progress
        NumberAnimation {
            id: transitionAnimation
            target: root
            property: "transitionProgress"
            from: 0.0
            to: 1.0
            duration: transitionType == "stripes" ? 2400 : 1500
            easing.type: Easing.InOutCubic

            onFinished: {
                var tempSource = nextWallpaper.source;
                currentWallpaper.source = tempSource;
                transitionProgress = 0.0;

                Qt.callLater(() => {
                    nextWallpaper.source = "";
                    Qt.callLater(() => {
                        currentWallpaper.asynchronous = true;
                    });
                });
            }
        }

        function setWallpaperImmediate(source) {
            transitionAnimation.stop();
            transitionProgress = 0.0;
            nextWallpaper.source = "";
            currentWallpaper.source = "";

            Qt.callLater(() => {
                currentWallpaper.source = "file://" + source;
            });
        }

        function setWallpaperWithTransition(source) {
            if (source === currentWallpaper.source.toString().replace("file://", "")) {
                return;
            }

            if (transitioning) {
                transitionAnimation.stop();
                transitionProgress = 0;
                var newCurrentSource = nextWallpaper.source;
                currentWallpaper.source = newCurrentSource;

                Qt.callLater(() => {
                    nextWallpaper.source = "";
                    Qt.callLater(() => {
                        nextWallpaper.source = "file://" + source;
                        currentWallpaper.asynchronous = false;
                        transitionAnimation.start();
                    });
                });
                return;
            }

            nextWallpaper.source = "file://" + source;
            if (nextWallpaper.status === Image.Ready) {
                currentWallpaper.asynchronous = false;
                transitionAnimation.start();
            } else {
                nextWallpaper.pendingTransition = true;
            }
        }

        function changeWallpaper() {
            // Pick random transition
            var index = Math.floor(Math.random() * allTransitions.length);
            transitionType = allTransitions[index];

            switch (transitionType) {
            case "none":
                setWallpaperImmediate(futureWallpaper);
                break;
            case "wipe":
                wipeDirection = Math.floor(Math.random() * 4);
                setWallpaperWithTransition(futureWallpaper);
                break;
            case "disc":
                discCenterX = Math.random();
                discCenterY = Math.random();
                setWallpaperWithTransition(futureWallpaper);
                break;
            case "stripes":
                stripesCount = Math.round(Math.random() * 20 + 4);
                stripesAngle = Math.random() * 360;
                setWallpaperWithTransition(futureWallpaper);
                break;
            default:
                setWallpaperWithTransition(futureWallpaper);
                break;
            }
        }
    }
}
