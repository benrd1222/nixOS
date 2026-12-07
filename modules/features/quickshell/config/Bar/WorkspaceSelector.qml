pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell

import "../Color.js" as Colors
import "../Components/"
import "../Services/"

Container {
    id: root

    property double barHeight: 25
    required property string monitor
    property double rowLeftMargin: 5
    property double workspaceButtonSpacing: 4
    property double workspaceCount: Math.max(1, workspaceList.length)
    readonly property var workspaceList: NiriService.workspacesFor(root.monitor)
    property double workspaceWidth: 17

    boxHeight: barHeight
    boxRadius: 8
    boxWidth: (2 * rowLeftMargin) + (workspaceCount * workspaceWidth) + ((workspaceCount - 1) * workspaceButtonSpacing)
    defaultItem: placeholder
    exclusiveMonitor: monitor

    Component {
        id: placeholder

        Item {}
    }

    RowLayout {
        spacing: root.workspaceButtonSpacing

        anchors {
            bottom: parent.bottom
            left: parent.left
            leftMargin: root.rowLeftMargin
            top: parent.top
        }

        Repeater {
            delegate: workspaceButton
            model: root.workspaceList
        }

        Component {
            id: workspaceButton

            Item {
                id: buttonRoot

                readonly property bool empty: modelData.active_window_id === null || modelData.active_window_id === undefined
                required property var modelData
                property double stateInt: NiriService.workspaceStateIndex(modelData)
                property variant workspaceColors: [Colors.accent, Colors.muted, Colors.surface2]

                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
                implicitHeight: root.barHeight - 7
                implicitWidth: root.workspaceWidth
                opacity: buttonRoot.empty && buttonRoot.stateInt == 2 ? 0.55 : 1

                TapHandler {
                    id: tapHandler

                    onTapped: NiriService.focusWorkspace(buttonRoot.modelData)
                }

                Rectangle {
                    anchors.fill: parent
                    color: buttonRoot.modelData.is_urgent ? Colors.red : buttonRoot.workspaceColors[buttonRoot.stateInt]
                    radius: 4

                    Behavior on color {
                        ColorAnimation {
                            duration: 120
                        }
                    }

                    CenteredText {
                        color: buttonRoot.stateInt == 2 && !buttonRoot.modelData.is_urgent ? Colors.text : Colors.base
                        text: buttonRoot.modelData.name ? buttonRoot.modelData.name.charAt(0) : buttonRoot.modelData.idx
                    }
                }
            }
        }
    }
}
