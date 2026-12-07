pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// The bar is the notification daemon: notifications are shown briefly in the
// clock (see Bar/Time.qml). 
//
//   quickshell ipc call notifications count
//   quickshell ipc call notifications list
//   quickshell ipc call notifications clear
Singleton {
    id: root

    property alias notif: server

    property var recent: []
    property int recentLimit: 20
    property int recentWindowMinutes: 10

    signal newNotification(notification: Notification)

    function dismiss(entry) {
        const notification = entry.notification;
        root.forget(notification);
        if (notification) {
            notification.dismiss();
        }
    }

    function dismissAll() {
        const entries = root.recent.slice();
        for (const entry of entries) {
            root.dismiss(entry);
        }
    }

    function forget(notification) {
        root.recent = root.recent.filter(entry => entry.notification !== notification);
    }

    function getLatestNotification() {
        let notificationList = server.trackedNotifications.values;
        if (notificationList.length <= 0) {
            return null;
        }
        return notificationList[notificationList.length - 1];
    }

    // The server advertises body markup, so strip tags for one-line display.
    function plainText(text) {
        return String(text || "").replace(/<[^>]*>/g, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, "\"").replace(/&#39;/g, "'").replace(/&amp;/g, "&").replace(/\s*\n\s*/g, " ").trim();
    }

    function remember(notification) {
        const entry = {
            "notification": notification,
            "appName": notification.appName || "",
            "summary": root.plainText(notification.summary),
            "body": root.plainText(notification.body),
            "critical": notification.urgency === NotificationUrgency.Critical,
            "receivedAt": Date.now(),
            "time": Qt.formatDateTime(new Date(), "HH:mm")
        };
        const others = root.recent.filter(e => e.notification !== notification);
        root.recent = [entry].concat(others).slice(0, root.recentLimit);
    }

    NotificationServer {
        id: server

        actionsSupported: true
        bodyMarkupSupported: true
        bodySupported: true
        imageSupported: true

        onNotification: notification => {
            notification.tracked = true;
            notification.closed.connect(() => root.forget(notification));
            root.remember(notification);
            root.newNotification(notification);
        }
    }

    IpcHandler {
        function clear(): void {
            root.dismissAll();
        }

        function count(): int {
            return root.recent.length;
        }

        function list(): string {
            if (root.recent.length === 0) {
                return "(no recent notifications)";
            }
            return root.recent.map(e => e.time + "  " + (e.appName || "?") + ": " + (e.summary || e.body)).join("\n");
        }

        target: "notifications"
    }

    Timer {
        interval: 30000
        repeat: true
        running: root.recent.length > 0

        onTriggered: {
            const cutoff = Date.now() - root.recentWindowMinutes * 60 * 1000;
            const kept = root.recent.filter(entry => entry.receivedAt >= cutoff);
            if (kept.length !== root.recent.length) {
                root.recent = kept;
            }
        }
    }
}
