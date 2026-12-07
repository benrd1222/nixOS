pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property string date: Qt.formatDateTime(clock.date, "dddd MMMM dd yyyy")
    readonly property string time: Qt.formatDateTime(clock.date, "HH:mm:ss")
    readonly property string today: Qt.formatDateTime(clock.date, "yyyy-MM-dd")

    SystemClock {
        id: clock

        precision: SystemClock.Seconds
    }
}
