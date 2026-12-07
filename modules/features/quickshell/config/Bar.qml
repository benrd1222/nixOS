pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "./Bar"
import "./Services/"
import "Color.js" as Colors

// One bar per screen. The window covers the whole screen but is click-through
// everywhere except the regions listed in `maskRegion`, which lets modules
// grow downwards when opened without the bar reserving that space.
Scope {
    Variants {
        id: panelDelegate

        delegate: panelWindow
        model: Quickshell.screens
    }

    Component {
        id: panelWindow

        PanelWindow {
            id: win

            property double barExclusionZone: IpcManager.tabletMode ? 35 : 15
            property double barMaxHeight: modelData.height
            // Niri identifies outputs by connector name ("DP-1", "eDP-1"),
            // which is also what Quickshell reports for the screen.
            readonly property bool onFocusedOutput: NiriService.isFocused(win.screenName)
            required property var modelData
            readonly property string screenName: modelData.name

            WlrLayershell.keyboardFocus: win.onFocusedOutput ? IpcManager.focusState : WlrKeyboardFocus.None
            WlrLayershell.namespace: "voidbar"
            color: "transparent"
            exclusionMode: ExclusionMode.Normal
            exclusiveZone: barExclusionZone
            implicitHeight: barMaxHeight
            mask: maskRegion
            screen: modelData

            // Dims the screen behind the power menu.
            Rectangle {
                id: dimOverlay

                color: Colors.crust
                implicitHeight: win.modelData.height
                implicitWidth: win.modelData.width
                opacity: IpcManager.logoutMenuOpen ? 0.8 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                    }
                }
            }

            Region {
                id: maskRegion

                Region {
                    item: launcher
                }

                Region {
                    item: left
                }

                Region {
                    item: center
                }

                Region {
                    item: right
                }
            }

            anchors {
                left: true
                right: true
                top: true
            }

            MultiEffect {
                anchors.fill: rowContainer
                shadowBlur: 1.5
                shadowColor: Colors.crust
                shadowEnabled: true
                shadowHorizontalOffset: 5
                shadowOpacity: 1
                shadowVerticalOffset: 3
                source: rowContainer
            }

            Item {
                id: rowContainer

                anchors {
                    fill: parent
                    leftMargin: 3
                    rightMargin: 3
                    topMargin: 3
                }

                Launcher {
                    id: launcher

                    active: win.onFocusedOutput
                }

                Row {
                    id: left

                    anchors {
                        left: parent.left
                        top: parent.top
                    }

                    WorkspaceSelector {
                        monitor: win.screenName
                    }
                }

                Row {
                    id: center

                    anchors {
                        horizontalCenter: parent.horizontalCenter
                        top: parent.top
                    }

                    Time {
                        monitor: win.screenName
                    }
                }

                Row {
                    id: right

                    spacing: 5

                    anchors {
                        right: parent.right
                        top: parent.top
                    }

                    Network {
                        monitor: win.screenName
                    }

                    Bluetooth {
                        monitor: win.screenName
                    }

                    Battery {
                        monitor: win.screenName
                    }
                }
            }
        }
    }
}
