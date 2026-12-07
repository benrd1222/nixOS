pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

import "../Color.js" as Colors
import "../Components/"
import "../Services/"

// The centre module. Normally a clock; it temporarily turns into
//   - a notification toast   (5 s after a notification arrives)
//   - a now-playing toast    (3 s after the track changes; left-click
//                             previous, right-click next)
//   - a month calendar       (while hovered; scroll to change month)
//   - a notification inbox   (click while hovered; lists what came in during
//                             the last NotificationManager.recentWindowMinutes.
//                             Click a card to dismiss it, right-click to go
//                             back to the calendar)
Container {
    id: root

    readonly property double calendarCellHeight: 24
    readonly property double calendarCellWidth: 32
    readonly property double calendarHeaderHeight: 25
    readonly property double calendarHeight: root.calendarHeaderHeight + 18 + 6 * root.calendarCellHeight + 8 + 6
    property int calendarOffset: 0
    readonly property double calendarWidth: 7 * root.calendarCellWidth + 24
    readonly property double inboxCardHeight: 46
    readonly property double inboxEmptyHeight: 30
    readonly property double inboxHeaderHeight: 25
    readonly property double inboxHeight: {
        const body = root.inboxShown > 0 ? root.inboxShown * root.inboxCardHeight + (root.inboxShown - 1) * root.inboxSpacing : root.inboxEmptyHeight;
        return root.inboxHeaderHeight + body + 6;
    }
    readonly property int inboxMaxShown: 5
    property bool inboxOpen: false
    readonly property int inboxShown: Math.min(NotificationManager.recent.length, root.inboxMaxShown)
    readonly property double inboxSpacing: 5
    readonly property string mode: {
        if (IpcManager.logoutMenuOpen && root.onFocusedOutput) {
            return "logout";
        }
        if (root.onFocusedOutput && root.toast !== "time") {
            return root.toast;
        }
        if (root.hovered) {
            return root.inboxOpen ? "inbox" : "calendar";
        }
        return "time";
    }

    required property string monitor
    property var notification: null
    readonly property bool onFocusedOutput: NiriService.isFocused(root.monitor)

    // "time", "notified" or "mpris"
    property string toast: "time"
    readonly property string trackTitle: MprisManager.trackTitle

    function syncView() {
        if (root.mode === "notified") {
            root.stack.replace(notificationView);
        } else if (root.mode === "mpris") {
            root.stack.replace(mprisView);
        } else if (root.mode === "logout") {
            root.stack.replace(logoutView);
        } else if (root.mode === "inbox") {
            root.stack.replace(inboxView);
        } else if (root.mode === "calendar") {
            root.stack.replace(calendarView);
        }
    }

    boxColor: root.mode === "logout" ? Colors.surface0 : Colors.accent
    boxHeight: {
        if (root.mode === "logout") {
            return 84;
        } else if (root.mode === "inbox") {
            return root.inboxHeight;
        } else if (root.mode === "calendar") {
            return root.calendarHeight;
        }
        return IpcManager.tabletMode ? 33 : 25;
    }
    boxRadius: {
        if (root.mode === "logout") {
            return 14;
        } else if (root.mode === "inbox" || root.mode === "calendar") {
            return 12;
        }
        return 9;
    }
    boxWidth: {
        if (root.mode === "logout") {
            return 400;
        } else if (root.mode === "notified" || root.mode === "mpris") {
            return 380;
        } else if (root.mode === "inbox") {
            return IpcManager.tabletMode ? 600 : 380;
        } else if (root.mode === "calendar") {
            return root.calendarWidth;
        }
        return IpcManager.tabletMode ? 600 : 100;
    }
    defaultItem: timeView
    exclusiveMonitor: root.monitor

    overriden: root.mode !== "time"

    onHoveredChanged: {
        if (!root.hovered) {
            root.inboxOpen = false;
            root.calendarOffset = 0;
        }
    }

    onModeChanged: Qt.callLater(root.syncView)
    onTrackTitleChanged: {
        if (root.trackTitle !== "" && MprisManager.getPlaying()) {
            root.toast = "mpris";
            toastTimer.interval = 3000;
            toastTimer.restart();
        }
    }

    Connections {
        function onNewNotification(notification) {
            root.notification = notification;
            root.toast = "notified";
            toastTimer.interval = 5000;
            toastTimer.restart();
        }

        target: NotificationManager
    }

    Timer {
        id: toastTimer

        repeat: false

        onTriggered: root.toast = "time"
    }

    TapHandler {
        acceptedButtons: Qt.LeftButton

        onTapped: {
            if (root.mode === "calendar") {
                root.inboxOpen = true;
            }
        }
    }

    // Right-click the inbox to go back to the calendar.
    TapHandler {
        acceptedButtons: Qt.RightButton

        onTapped: {
            if (root.mode === "inbox") {
                root.inboxOpen = false;
            }
        }
    }

    Component {
        id: timeView

        Item {
            CenteredText {
                text: IpcManager.tabletMode ? TimeManager.time + "  -  " + TimeManager.date : TimeManager.time
            }
        }
    }

    Component {
        id: notificationView

        Item {
            StyledText {
                horizontalAlignment: Text.AlignHCenter
                text: {
                    const n = root.notification;
                    if (!n) {
                        return "";
                    }
                    const body = n.body ? "  -  " + n.body.replace(/\n/g, " ") : "";
                    return "󰂚 " + (n.summary || n.appName || "Notification") + body;
                }
                textFormat: Text.PlainText
                verticalAlignment: Text.AlignVCenter

                anchors {
                    fill: parent
                    leftMargin: 10
                    rightMargin: 10
                }
            }

            // Click to dismiss.
            TapHandler {
                onTapped: {
                    if (root.notification) {
                        root.notification.dismiss();
                    }
                    root.toast = "time";
                }
            }
        }
    }

    Component {
        id: inboxView

        Item {
            id: inboxRoot

            Item {
                id: inboxHeader

                height: root.inboxHeaderHeight

                anchors {
                    left: parent.left
                    leftMargin: 10
                    right: parent.right
                    rightMargin: 10
                    top: parent.top
                }

                StyledText {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    fontSize: 10
                    text: {
                        const total = NotificationManager.recent.length;
                        if (total === 0) {
                            return "󰂚 Notifications";
                        }
                        const hidden = total - root.inboxShown;
                        return "󰂚 " + total + " new" + (hidden > 0 ? "  (+" + hidden + ")" : "");
                    }
                }

                CenteredText {
                    text: TimeManager.time
                }

                StyledText {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    fontSize: 10
                    opacity: clearHover.hovered ? 1 : 0.65
                    text: "󰎟 Clear"
                    visible: NotificationManager.recent.length > 0

                    HoverHandler {
                        id: clearHover
                    }

                    TapHandler {
                        onTapped: NotificationManager.dismissAll()
                    }
                }
            }

            // Empty state.
            Rectangle {
                color: Colors.surface1
                height: root.inboxEmptyHeight
                radius: 8
                visible: NotificationManager.recent.length === 0

                anchors {
                    left: parent.left
                    leftMargin: 6
                    right: parent.right
                    rightMargin: 6
                    top: inboxHeader.bottom
                }

                CenteredText {
                    color: Colors.subtext
                    fontSize: 9
                    fontWeight: 5
                    text: "No new notifications"
                }
            }

            Column {
                spacing: root.inboxSpacing

                anchors {
                    left: parent.left
                    leftMargin: 6
                    right: parent.right
                    rightMargin: 6
                    top: inboxHeader.bottom
                }

                Repeater {
                    model: NotificationManager.recent.slice(0, root.inboxMaxShown)

                    delegate: Rectangle {
                        id: card

                        required property var modelData

                        clip: true
                        color: cardHover.hovered ? Colors.surface2 : Colors.surface1
                        implicitHeight: root.inboxCardHeight
                        radius: 8
                        width: parent ? parent.width : 0

                        Behavior on color {
                            ColorAnimation {
                                duration: 100
                            }
                        }

                        HoverHandler {
                            id: cardHover
                        }

                        TapHandler {
                            onTapped: NotificationManager.dismiss(card.modelData)
                        }

                        // Urgency stripe.
                        Rectangle {
                            color: card.modelData.critical ? Colors.red : Colors.accent
                            radius: 2
                            width: 3

                            anchors {
                                bottom: parent.bottom
                                bottomMargin: 8
                                left: parent.left
                                leftMargin: 6
                                top: parent.top
                                topMargin: 8
                            }
                        }

                        Column {
                            spacing: 2

                            anchors {
                                left: parent.left
                                leftMargin: 16
                                right: parent.right
                                rightMargin: 10
                                verticalCenter: parent.verticalCenter
                            }

                            Item {
                                implicitHeight: summaryText.implicitHeight
                                width: parent.width

                                StyledText {
                                    id: summaryText

                                    anchors.left: parent.left
                                    anchors.right: metaText.left
                                    anchors.rightMargin: 8
                                    color: Colors.text
                                    fontSize: 11
                                    text: card.modelData.summary || card.modelData.appName || "Notification"
                                    textFormat: Text.PlainText
                                }

                                StyledText {
                                    id: metaText

                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: cardHover.hovered ? Colors.red : Colors.subtext
                                    elide: Text.ElideNone
                                    fontSize: 8
                                    fontWeight: 5
                                    text: cardHover.hovered ? "󰅖" : (card.modelData.appName ? card.modelData.appName + " · " : "") + card.modelData.time
                                    textFormat: Text.PlainText
                                }
                            }

                            StyledText {
                                color: Colors.subtext
                                fontSize: 9
                                fontWeight: 5
                                text: card.modelData.body
                                textFormat: Text.PlainText
                                visible: text !== ""
                                width: parent.width
                            }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: calendarView

        Item {
            id: calendarRoot

            readonly property int weekStart: ((Qt.locale().firstDayOfWeek % 7) + 7) % 7
            readonly property var viewMonth: {
                const parts = TimeManager.today.split("-");
                return new Date(Number(parts[0]), Number(parts[1]) - 1 + root.calendarOffset, 1);
            }

            readonly property var cells: {
                const year = calendarRoot.viewMonth.getFullYear();
                const month = calendarRoot.viewMonth.getMonth();
                const lead = (calendarRoot.viewMonth.getDay() - calendarRoot.weekStart + 7) % 7;
                const result = [];
                for (let i = 0; i < 42; i++) {
                    const day = new Date(year, month, 1 - lead + i);
                    result.push({
                        "day": day.getDate(),
                        "inMonth": day.getMonth() === month,
                        "isToday": Qt.formatDate(day, "yyyy-MM-dd") === TimeManager.today,
                        "weekend": day.getDay() === 0 || day.getDay() === 6
                    });
                }
                return result;
            }

            // Touchpads send many small wheel steps; collect them into notches.
            property real wheelAccum: 0

            // Header strip: month and year, plus the clock.
            Item {
                id: calendarHeader

                height: root.calendarHeaderHeight

                anchors {
                    left: parent.left
                    leftMargin: 10
                    right: parent.right
                    rightMargin: 10
                    top: parent.top
                }

                StyledText {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    fontSize: 10
                    text: "󰃭 " + Qt.formatDate(calendarRoot.viewMonth, "MMMM yyyy")
                }

                StyledText {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    fontSize: 10
                    text: TimeManager.time
                }
            }

            Rectangle {
                color: Colors.surface1
                radius: 8

                anchors {
                    bottom: parent.bottom
                    bottomMargin: 6
                    left: parent.left
                    leftMargin: 6
                    right: parent.right
                    rightMargin: 6
                    top: calendarHeader.bottom
                }

                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 4

                    Row {
                        Repeater {
                            model: 7

                            delegate: Item {
                                id: weekdayCell

                                required property int index

                                height: 18
                                width: root.calendarCellWidth

                                CenteredText {
                                    color: Colors.muted
                                    fontSize: 8
                                    text: Qt.locale().dayName((calendarRoot.weekStart + weekdayCell.index) % 7, Locale.ShortFormat).slice(0, 2)
                                }
                            }
                        }
                    }

                    Grid {
                        columns: 7

                        Repeater {
                            model: calendarRoot.cells

                            delegate: Item {
                                id: dayCell

                                required property var modelData

                                height: root.calendarCellHeight
                                width: root.calendarCellWidth

                                Rectangle {
                                    anchors.centerIn: parent
                                    color: Colors.accent
                                    height: root.calendarCellHeight - 4
                                    radius: 6
                                    visible: dayCell.modelData.isToday
                                    width: root.calendarCellWidth - 6
                                }

                                CenteredText {
                                    color: {
                                        if (dayCell.modelData.isToday) {
                                            return Colors.base;
                                        } else if (!dayCell.modelData.inMonth) {
                                            return Colors.overlay;
                                        }
                                        return dayCell.modelData.weekend ? Colors.subtext : Colors.text;
                                    }
                                    fontSize: 9
                                    fontWeight: dayCell.modelData.isToday ? 8 : 5
                                    text: dayCell.modelData.day
                                }
                            }
                        }
                    }
                }
            }

            MouseArea {
                acceptedButtons: Qt.NoButton
                anchors.fill: parent

                onWheel: wheel => {
                    calendarRoot.wheelAccum += wheel.angleDelta.y;
                    while (calendarRoot.wheelAccum >= 120) {
                        root.calendarOffset -= 1;
                        calendarRoot.wheelAccum -= 120;
                    }
                    while (calendarRoot.wheelAccum <= -120) {
                        root.calendarOffset += 1;
                        calendarRoot.wheelAccum += 120;
                    }
                }
            }
        }
    }

    Component {
        id: mprisView

        Item {
            id: mprisRoot

            property real progress: MprisManager.getProgress()

            StyledText {
                horizontalAlignment: Text.AlignHCenter
                text: "󰝚 " + MprisManager.trackTitle + (MprisManager.trackArtist !== "" ? "  -  " + MprisManager.trackArtist : "")
                textFormat: Text.PlainText
                verticalAlignment: Text.AlignVCenter

                anchors {
                    fill: parent
                    leftMargin: 10
                    rightMargin: 10
                }
            }

            // Playback progress along the bottom edge.
            Rectangle {
                color: Colors.deepBlue
                height: 3
                width: parent.width * mprisRoot.progress

                anchors {
                    bottom: parent.bottom
                    left: parent.left
                }
            }

            // Players do not push position updates; poll while visible.
            Timer {
                interval: 500
                repeat: true
                running: true

                onTriggered: mprisRoot.progress = MprisManager.getProgress()
            }

            TapHandler {
                acceptedButtons: Qt.LeftButton

                onTapped: MprisManager.prev()
            }

            TapHandler {
                acceptedButtons: Qt.RightButton

                onTapped: MprisManager.skip()
            }
        }
    }

    Component {
        id: logoutView

        Item {
            id: logoutRoot

            focus: true

            // Take key input as soon as the menu is on screen.
            Component.onCompleted: logoutRoot.forceActiveFocus()
            StackView.onActivated: logoutRoot.forceActiveFocus()
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) {
                    IpcManager.closeLogoutMenu();
                    event.accepted = true;
                    return;
                }
                const pressed = (event.text || "").toUpperCase();
                for (const action of root.powerActions) {
                    if (action.key === pressed) {
                        root.runPowerAction(action);
                        event.accepted = true;
                        return;
                    }
                }
            }

        }
    }
}
