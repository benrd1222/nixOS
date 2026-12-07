pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell

import "../Color.js" as Colors
import "../Components/"
import "../Services/"

// Battery level. Hidden on machines without a laptop battery; hover for the
// charge/discharge rate, click for charge rate and time remaining.
Container {
    id: root

    property double batteryDisplayHeight: 100
    // Output name of the screen this bar is on.
    required property string monitor
    property double radius: 9

    animOffset: 150
    boxColor: Colors.green
    boxHeight: 25
    boxHeightOpened: root.batteryDisplayHeight
    boxRadius: radius
    boxWidth: 60
    boxWidthOpened: 450
    defaultItem: icon
    exclusiveMonitor: root.monitor
    exclusiveToScreen: true
    forceHidden: !BatteryManager.hasLaptopBattery
    hoverCaption: BatteryManager.getChargingRateFormat()
    hoverItem: hoverDetail
    openedItem: batteryDisplay

    Component {
        id: icon

        Item {
            BatteryGradient {}

            CenteredText {
                propo: true
                text: BatteryManager.getBatteryText()
            }
        }
    }

    Component {
        id: hoverDetail

        Item {
            // Follow the box's (larger, hovered) corner radius.
            BatteryGradient {
                radius: root.rect.radius
            }

            Item {
                height: root.boxHeight

                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                }

                CenteredText {
                    propo: true
                    text: BatteryManager.getBatteryText()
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

    Component {
        id: batteryDisplay

        Item {
            id: batteryDisplayRoot

            property double innerMargin: 5
            property double outerMargin: 6

            BatteryGradient {}

            Rectangle {
                id: batteryBackground

                anchors.fill: parent
                anchors.margins: batteryDisplayRoot.outerMargin
                color: Colors.surface1
                radius: 8

                RowLayout {
                    anchors.fill: parent

                    Rectangle {
                        id: percentBox

                        property double percentBoxRadius: 5
                        readonly property double side: root.batteryDisplayHeight - (batteryDisplayRoot.innerMargin * 2) - (batteryDisplayRoot.outerMargin * 2)

                        Layout.fillHeight: true
                        Layout.margins: batteryDisplayRoot.innerMargin
                        color: Colors.text
                        implicitWidth: percentBox.side
                        radius: 5

                        Rectangle {
                            color: BatteryManager.getBatteryColor()
                            implicitHeight: percentBox.side * BatteryManager.percentage
                            radius: percentBox.percentBoxRadius

                            anchors {
                                bottom: parent.bottom
                                left: parent.left
                                right: parent.right
                            }
                        }

                        CenteredText {
                            fontSize: 15
                            text: BatteryManager.getBatteryPercentage(BatteryManager.mainBattery) + "%"
                        }
                    }

                    Column {
                        id: batColumn

                        property var batInfo: BatteryManager.getMainBatteryInfo()

                        Layout.alignment: Qt.AlignVCenter
                        Layout.fillWidth: true

                        StyledText {
                            color: Colors.text
                            fontSize: 14
                            text: "Battery - " + batColumn.batInfo["name"]
                        }

                        StyledText {
                            color: Colors.subtext
                            fontSize: 12
                            fontWeight: 5
                            text: batColumn.batInfo["energy"] + "/" + batColumn.batInfo["capacity"] + "Wh - " + BatteryManager.getChargingRateFormat()
                        }

                        StyledText {
                            color: Colors.subtext
                            fontSize: 12
                            fontWeight: 5
                            text: BatteryManager.getTimeFormat()
                        }
                    }
                }
            }
        }
    }

    component BatteryGradient: MidpointGradient {
        anchors.fill: parent
        angle: -45
        blur: 0.6
        color: BatteryManager.getBatteryColor()
        midpoint: 0.55
        radius: root.radius
    }
}
