import QtQuick
import "../../../service" as Service

Loader {
    id: workspacesLoader
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    source: Qt.resolvedUrl("WorkspaceIndicatorHorizontal.qml")
}
