import QtQuick
import QtQuick.Controls
import Quickshell

import "../Color.js" as Colors
import "../Services/"

// The rounded box every bar module is built on. It shows `defaultItem`,
// grows slightly on hover, and expands to show `openedItem` when clicked.
// Modules marked `exclusiveToScreen` slide off the top of every screen
//
// Hover detail: set `hoverCaption` and the box grows downwards on hover to
// show that line of small text under the module's normal content, sized to
// fit the text. A module that needs its own hover view (e.g. a background
// that has to fill the taller box) sets `hoverItem` as well; the caption is
// still used to size the box.
Item {
    id: root

    property bool _fullyHidden: false
    property bool _widthCollapsed: false
    property double animOffset: 0
    property color boxColor: Colors.surface0
    property double boxHeight: 28
    readonly property double boxHeightHovered: root.hasHoverDetail ? root.boxHeight + root.hoverCaptionHeight : root.boxHeight + 2
    property double boxHeightOpened: 150
    property bool boxOpened: false
    property double boxRadius: 9
    property double boxRadiusOpened: 12
    property double boxWidth: 100
    readonly property double boxWidthHovered: root.hasHoverDetail ? Math.max(root.boxWidth + 2, Math.min(root.hoverCaptionMaxWidth, Math.ceil(captionMetrics.advanceWidth) + 18)) : root.boxWidth + 2
    property double boxWidthOpened: 200
    readonly property double calculatedTopMargin: {
        if (!root.exclusiveToScreen) {
            return visibleTopMargin;
        }

        if (NiriService.isFocused(root.exclusiveMonitor)) {
            if (!root.forceHidden) {
                return visibleTopMargin;
            } else if (root.hoverableWhenHidden) {
                return 7 - root.boxHeight - 5;
            }
        }

        return -4 - root.boxHeight - 5;
    }
    property Component defaultItem

    required property string exclusiveMonitor
    property bool exclusiveToScreen: false
    property bool forceHidden: false
    readonly property bool hasHoverDetail: root.hoverCaption !== "" || root.hoverItem !== null
    property alias hover: hoverHandler
    property bool hoverableWhenHidden: false

    // Small text shown under the icon while hovered. Empty = plain hover.
    property string hoverCaption: ""
    property double hoverCaptionHeight: 14
    property double hoverCaptionMaxWidth: 220
    property double hoverCaptionSize: 8
    property bool hovered: false

    // Optional custom hover view; defaults to defaultItem + hoverCaption.
    property Component hoverItem: null
    property Component openedItem

    // Set by a module that drives the box size and content itself.
    property bool overriden: false
    property alias rect: container
    property alias stack: containerContent
    property alias tap: tapHandler
    property double visibleTopMargin: 0

    implicitHeight: boxHeight
    implicitWidth: root._widthCollapsed ? 0 : root.boxWidth
    visible: !root._fullyHidden

    Behavior on anchors.topMargin {
        NumberAnimation {
            duration: 200 + root.animOffset
            easing.type: Easing.InOutBack
        }
    }
    Behavior on boxRadius {
        SpringAnimation {
            damping: 0.3
            spring: 3
        }
    }
    Behavior on implicitHeight {
        SpringAnimation {
            damping: 0.3
            spring: 3
        }
    }
    Behavior on implicitWidth {
        SpringAnimation {
            damping: 0.3
            spring: 3
        }
    }

    states: [
        State {
            name: "closed"
            when: root.hovered == false && root.boxOpened == false && root.overriden == false && IpcManager.tabletMode == false

            PropertyChanges {
                container.radius: root.boxRadius
                root.implicitHeight: root.boxHeight
                root.implicitWidth: root._widthCollapsed ? 0 : root.boxWidth
            }

            StateChangeScript {
                script: {
                    root.stack.replace(root.defaultItem);
                }
            }
        },
        State {
            name: "tablet"
            when: root.boxOpened == false && root.overriden == false && IpcManager.tabletMode == true

            PropertyChanges {
                container.radius: root.boxRadius
                root.implicitHeight: 33
                root.implicitWidth: root._widthCollapsed ? 0 : root.boxWidth
            }

            StateChangeScript {
                script: {
                    root.stack.replace(root.defaultItem);
                }
            }
        },
        State {
            name: "hovered"
            when: root.hovered == true && root.boxOpened == false && root.overriden == false

            PropertyChanges {
                container.radius: root.boxRadius + 3
                root.implicitHeight: IpcManager.tabletMode ? 35 : root.boxHeightHovered
                root.implicitWidth: root.boxWidthHovered
            }

            StateChangeScript {
                script: {
                    if (IpcManager.tabletMode == false) {
                        if (root.hoverItem) {
                            root.stack.replace(root.hoverItem);
                        } else if (root.hoverCaption !== "") {
                            root.stack.replace(captionHoverItem);
                        } else {
                            root.stack.replace(root.defaultItem);
                        }
                    }
                }
            }
        },
        State {
            name: "opened"
            when: root.boxOpened == true && root.hovered == true && root.overriden == false

            PropertyChanges {
                container.radius: root.boxRadiusOpened
                root.implicitHeight: root.boxHeightOpened
                root.implicitWidth: root.boxWidthOpened
            }

            StateChangeScript {
                script: {
                    root.stack.replace(root.openedItem);
                }
            }
        }
    ]

    onForceHiddenChanged: {
        if (root.forceHidden == true) {
            hideTimer.restart();
        } else {
            hideTimer.stop();
            subHideTimer.stop();
            root._fullyHidden = false;
            root._widthCollapsed = false;
        }
    }

    Component.onCompleted: {
        if (root.forceHidden) {
            root._widthCollapsed = true;
            root._fullyHidden = true;
        }
    }

    TextMetrics {
        id: captionMetrics

        font.family: "FiraMono Nerd Font"
        font.pointSize: root.hoverCaptionSize
        font.weight: 600
        text: root.hoverCaption
    }

    // Built-in hover view
    Component {
        id: captionHoverItem

        Item {
            Loader {
                height: root.boxHeight
                sourceComponent: root.defaultItem

                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                }
            }

            StyledText {
                fontSize: root.hoverCaptionSize
                fontWeight: 6
                horizontalAlignment: Text.AlignHCenter
                text: root.hoverCaption
                textFormat: Text.PlainText

                anchors {
                    bottom: parent.bottom
                    bottomMargin: 3
                    left: parent.left
                    leftMargin: 8
                    right: parent.right
                    rightMargin: 8
                }
            }
        }
    }

    Timer {
        id: hideTimer

        interval: 250
        repeat: false
        running: false

        onTriggered: {
            root._widthCollapsed = true;
            subHideTimer.restart();
        }
    }

    Timer {
        id: subHideTimer

        interval: 200
        repeat: false
        running: false

        onTriggered: {
            root._fullyHidden = true;
        }
    }

    anchors {
        top: parent.top
        topMargin: calculatedTopMargin
    }

    HoverHandler {
        id: hoverHandler

        onHoveredChanged: {
            if (hoverHandler.hovered == true) {
                root.hovered = true;
            } else {
                root.hovered = false;
                root.boxOpened = false;
            }
        }
    }

    TapHandler {
        id: tapHandler

        onTapped: {
            if (root.openedItem) {
                root.boxOpened = true;
            }
        }
    }

    TapHandler {
        id: touchScreenTapHandler

        acceptedDevices: PointerDevice.TouchScreen

        onGrabChanged: state => {
            if (state == 1) {
                if (root.openedItem) {
                    root.hovered = true;
                    root.boxOpened = true;
                }
            } else if (state == 2) {
                root.hovered = false;
                root.boxOpened = false;
            }
        }
    }

    Rectangle {
        id: container

        anchors.fill: parent
        clip: true
        color: root.boxColor
        radius: root.boxRadius

        Behavior on radius {
            NumberAnimation {
                duration: 300
            }
        }

        StackView {
            id: containerContent

            anchors.fill: parent

            replaceEnter: Transition {
                PropertyAnimation {
                    duration: 100
                    from: 0
                    property: "opacity"
                    to: 1
                }
            }
            replaceExit: Transition {
                PropertyAnimation {
                    duration: 100
                    from: 1
                    property: "opacity"
                    to: 0
                }
            }

            Component.onCompleted: containerContent.push(root.defaultItem)
        }
    }
}
