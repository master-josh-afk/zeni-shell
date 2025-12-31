import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

import "../../theme"
import "../../../service" as Service

PanelWindow {
    id: devToolsWindow

    required property var screen
    property bool isOpen: false
    property string currentCategory: ""  // Empty = main menu, otherwise shows sub-list

    // Terminal runner
    Process {
        id: terminalRunner
    }

    function runInTerminal(cmd, holdOpen) {
        var hold = holdOpen !== false;
        var script = hold ? cmd + "; echo; echo -e '\\033[32m✓ Done. Press Enter to close...\\033[0m'; read" : cmd;
        terminalRunner.command = ["sh", "-c", "kitty -e sh -c '" + script + "' 2>/dev/null || " + "alacritty -e sh -c '" + script + "' 2>/dev/null || " + "foot sh -c '" + script + "' 2>/dev/null || " + "gnome-terminal -- sh -c '" + script + "' 2>/dev/null || " + "konsole -e sh -c '" + script + "' 2>/dev/null || " + "xterm -e sh -c '" + script + "'"];
        terminalRunner.running = true;
    }

    function runDetached(cmd) {
        terminalRunner.command = ["sh", "-c", cmd + " &"];
        terminalRunner.running = true;
    }

    function open() {
        currentCategory = "";
        isOpen = true;
    }

    function close() {
        isOpen = false;
    }

    // Data
    property var categories: [
        { id: "quick", icon: "bolt", title: "Quick Actions", desc: "Common tools" },
        { id: "install", icon: "download", title: "Install", desc: "Apps & packages" },
        { id: "git", icon: "commit", title: "Git", desc: "Version control" },
        { id: "docker", icon: "deployed_code", title: "Docker", desc: "Containers" },
        { id: "system", icon: "monitoring", title: "System", desc: "Info & monitoring" }
    ]

    property var items: {
        "quick": [
            { icon: "terminal", title: "Terminal", cmd: "kitty || alacritty || foot", detached: true },
            { icon: "folder_open", title: "Files", cmd: "nautilus || dolphin || thunar", detached: true },
            { icon: "code", title: "VS Code", cmd: "code", detached: true },
            { icon: "edit_note", title: "Neovim", cmd: "nvim", detached: false },
            { icon: "web", title: "Browser", cmd: "firefox || chromium", detached: true },
            { icon: "bug_report", title: "Htop", cmd: "htop", detached: false }
        ],
        "install": [
            { icon: "code", title: "VS Code", cmd: "yay -S --noconfirm visual-studio-code-bin || sudo snap install code --classic" },
            { icon: "javascript", title: "Node.js", cmd: "curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash" },
            { icon: "code", title: "Python", cmd: "sudo pacman -S --noconfirm python python-pip || sudo apt install -y python3 python3-pip" },
            { icon: "memory", title: "Rust", cmd: "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh" },
            { icon: "speed", title: "Go", cmd: "sudo pacman -S --noconfirm go || sudo apt install -y golang" },
            { icon: "deployed_code", title: "Docker", cmd: "sudo pacman -S --noconfirm docker docker-compose || curl -fsSL https://get.docker.com | sh" },
            { icon: "edit_note", title: "Neovim", cmd: "sudo pacman -S --noconfirm neovim || sudo apt install -y neovim" },
            { icon: "commit", title: "Git", cmd: "sudo pacman -S --noconfirm git || sudo apt install -y git" },
            { icon: "hub", title: "GitHub CLI", cmd: "sudo pacman -S --noconfirm github-cli || sudo apt install -y gh" },
            { icon: "database", title: "PostgreSQL", cmd: "sudo pacman -S --noconfirm postgresql || sudo apt install -y postgresql" },
            { icon: "cached", title: "Redis", cmd: "sudo pacman -S --noconfirm redis || sudo apt install -y redis-server" },
            { icon: "web", title: "Nginx", cmd: "sudo pacman -S --noconfirm nginx || sudo apt install -y nginx" }
        ],
        "git": [
            { icon: "info", title: "Status", cmd: "git status" },
            { icon: "difference", title: "Diff", cmd: "git diff | less" },
            { icon: "history", title: "Log", cmd: "git log --oneline --graph -20" },
            { icon: "download", title: "Pull", cmd: "git pull" },
            { icon: "upload", title: "Push", cmd: "git push" },
            { icon: "account_tree", title: "Branches", cmd: "git branch -a" },
            { icon: "inventory", title: "Stash List", cmd: "git stash list" },
            { icon: "link", title: "Remotes", cmd: "git remote -v" }
        ],
        "docker": [
            { icon: "list", title: "Containers", cmd: "docker ps -a" },
            { icon: "image", title: "Images", cmd: "docker images" },
            { icon: "hub", title: "Volumes", cmd: "docker volume ls" },
            { icon: "lan", title: "Networks", cmd: "docker network ls" },
            { icon: "play_arrow", title: "Compose Up", cmd: "docker-compose up -d" },
            { icon: "stop", title: "Compose Down", cmd: "docker-compose down" },
            { icon: "article", title: "Logs", cmd: "docker-compose logs -f --tail=50", detached: false },
            { icon: "delete", title: "Prune", cmd: "docker system prune -f" },
            { icon: "monitoring", title: "Stats", cmd: "docker stats", detached: false }
        ],
        "system": [
            { icon: "bug_report", title: "Htop", cmd: "htop", detached: false },
            { icon: "storage", title: "Disk Usage", cmd: "df -h" },
            { icon: "memory", title: "Memory", cmd: "free -h" },
            { icon: "developer_board", title: "CPU Info", cmd: "lscpu | head -20" },
            { icon: "lan", title: "Network", cmd: "ip addr" },
            { icon: "dns", title: "Ports", cmd: "sudo ss -tulpn" },
            { icon: "update", title: "Update System", cmd: "sudo pacman -Syu || sudo apt update && sudo apt upgrade -y" }
        ]
    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Shortcut {
        sequence: "Escape"
        onActivated: {
            if (currentCategory !== "") {
                currentCategory = "";
            } else {
                devToolsWindow.close();
            }
        }
    }

    visible: isOpen
    color: "transparent"

    // Background overlay
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: devToolsWindow.isOpen ? 0.6 : 0
        Behavior on opacity { NumberAnimation { duration: M3Theme.animMedium } }
        MouseArea {
            anchors.fill: parent
            onClicked: devToolsWindow.close()
        }
    }

    // Main card
    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 380
        
        // Dynamic height based on content
        // Header (icon + title + spacing): 76, Divider + margins: 24, Bottom padding: 20
        property int headerHeight: 120
        property int categoryItemHeight: 62  // 64 height + 4 spacing
        property int subItemHeight: 56       // 52 height + 4 spacing
        property int currentItemCount: {
            if (currentCategory === "") {
                return categories.length;
            }
            return (items[currentCategory] || []).length;
        }
        property int currentItemSize: currentCategory === "" ? categoryItemHeight : subItemHeight
        property int contentHeight: headerHeight + (currentItemCount * currentItemSize) + 20
        
        height: Math.min(parent.height - 80, Math.max(300, contentHeight))
        
        Behavior on height {
            NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutCubic }
        }
        
        radius: 28
        color: M3Theme.m3SurfaceContainer
        border.color: M3Theme.m3OutlineVariant
        border.width: 1

        scale: devToolsWindow.isOpen ? 1 : 0.95
        opacity: devToolsWindow.isOpen ? 1 : 0
        Behavior on scale { NumberAnimation { duration: M3Theme.animMedium; easing.type: Easing.OutBack } }
        Behavior on opacity { NumberAnimation { duration: M3Theme.animNormal } }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 16

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                // Back button (when in sub-category)
                Rectangle {
                    width: 36
                    height: 36
                    radius: 18
                    color: backMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"
                    visible: currentCategory !== ""

                    Text {
                        anchors.centerIn: parent
                        text: "arrow_back"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: backMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: currentCategory = ""
                    }
                }

                Rectangle {
                    width: 44
                    height: 44
                    radius: 12
                    color: M3Theme.m3PrimaryContainer
                    visible: currentCategory === ""

                    Text {
                        anchors.centerIn: parent
                        text: "terminal"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 24
                        color: M3Theme.m3OnPrimaryContainer
                    }
                }

                Column {
                    spacing: 2

                    Text {
                        text: currentCategory === "" ? "Developer Tools" : categories.find(c => c.id === currentCategory)?.title || ""
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 20
                        font.weight: Font.Bold
                        color: M3Theme.m3OnSurface
                    }

                    Text {
                        text: currentCategory === "" ? "Quick actions" : categories.find(c => c.id === currentCategory)?.desc || ""
                        font.family: M3Theme.fontFamily
                        font.pixelSize: 13
                        color: M3Theme.m3OnSurfaceVariant
                    }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: 36
                    height: 36
                    radius: 18
                    color: closeMA.containsMouse ? M3Theme.m3SurfaceContainerHighest : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 20
                        color: M3Theme.m3OnSurfaceVariant
                    }

                    MouseArea {
                        id: closeMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: devToolsWindow.close()
                    }
                }
            }

            // Divider
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: M3Theme.m3OutlineVariant
                opacity: 0.5
            }

            // Slide container
            Item {
                id: slideContainer
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                // Main Categories List
                ListView {
                    id: categoryList
                    width: parent.width
                    height: parent.height
                    x: currentCategory === "" ? 0 : -width
                    opacity: currentCategory === "" ? 1 : 0
                    visible: opacity > 0
                    clip: true
                    spacing: 4

                    Behavior on x {
                        NumberAnimation { duration: M3Theme.animSlow; easing.type: Easing.OutCubic }
                    }
                    Behavior on opacity {
                        NumberAnimation { duration: M3Theme.animMedium }
                    }

                boundsBehavior: Flickable.StopAtBounds
                flickDeceleration: 800
                maximumFlickVelocity: 2500
                synchronousDrag: true

                Behavior on contentY {
                    NumberAnimation { duration: M3Theme.animFast; easing.type: Easing.OutQuad }
                }

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: function(event) {
                        var delta = -event.angleDelta.y;
                        var newY = categoryList.contentY + delta;
                        newY = Math.max(0, Math.min(newY, categoryList.contentHeight - categoryList.height));
                        categoryList.contentY = newY;
                    }
                }

                model: categories

                delegate: Rectangle {
                    width: categoryList.width
                    height: 64
                    radius: 16
                    color: catMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 14

                        Rectangle {
                            width: 44
                            height: 44
                            radius: 12
                            color: M3Theme.m3SurfaceContainerHighest

                            Text {
                                anchors.centerIn: parent
                                text: modelData.icon
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 22
                                color: M3Theme.m3Primary
                            }
                        }

                        Column {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: modelData.title
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 15
                                font.weight: Font.Medium
                                color: M3Theme.m3OnSurface
                            }

                            Text {
                                text: modelData.desc
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 12
                                color: M3Theme.m3OnSurfaceVariant
                            }
                        }

                        Text {
                            text: "chevron_right"
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 22
                            color: M3Theme.m3OnSurfaceVariant
                            opacity: 0.6
                        }
                    }

                    MouseArea {
                        id: catMA
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: currentCategory = modelData.id
                    }
                }

                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                }

                // Sub-items List (slides in from right)
                ListView {
                    id: itemList
                    width: parent.width
                    height: parent.height
                    x: currentCategory !== "" ? 0 : width
                    opacity: currentCategory !== "" ? 1 : 0
                    visible: opacity > 0
                    clip: true
                    spacing: 4

                    Behavior on x {
                        NumberAnimation { duration: M3Theme.animSlow; easing.type: Easing.OutCubic }
                    }
                    Behavior on opacity {
                        NumberAnimation { duration: M3Theme.animMedium }
                    }

                    boundsBehavior: Flickable.StopAtBounds
                    flickDeceleration: 800
                    maximumFlickVelocity: 2500
                    synchronousDrag: true

                    Behavior on contentY {
                        NumberAnimation { duration: M3Theme.animFast; easing.type: Easing.OutQuad }
                    }

                    WheelHandler {
                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                        onWheel: function(event) {
                            var delta = -event.angleDelta.y;
                            var newY = itemList.contentY + delta;
                            newY = Math.max(0, Math.min(newY, itemList.contentHeight - itemList.height));
                            itemList.contentY = newY;
                        }
                    }

                    model: items[currentCategory] || []

                    delegate: Rectangle {
                        width: itemList.width
                        height: 52
                        radius: 14
                        color: itemMA.containsMouse ? M3Theme.m3SurfaceContainerHigh : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 12

                            Rectangle {
                                width: 36
                                height: 36
                                radius: 10
                                color: M3Theme.m3SurfaceContainerHighest

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.icon
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 20
                                    color: M3Theme.m3OnSurfaceVariant
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: modelData.title
                                font.family: M3Theme.fontFamily
                                font.pixelSize: 14
                                font.weight: Font.Medium
                                color: M3Theme.m3OnSurface
                            }

                            Text {
                                text: "play_arrow"
                                font.family: "Material Symbols Outlined"
                                font.pixelSize: 18
                                color: M3Theme.m3Primary
                                opacity: 0.7
                            }
                        }

                        MouseArea {
                            id: itemMA
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (modelData.detached) {
                                    runDetached(modelData.cmd);
                                } else {
                                    runInTerminal(modelData.cmd);
                                }
                                devToolsWindow.close();
                            }
                        }
                    }

                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                }
            }
        }
    }
}
