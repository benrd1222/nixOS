pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower

import "../Color.js" as Colors

// Requires upower
Singleton {
    id: root

    readonly property bool charging: mainBattery != null && (mainBattery.state == UPowerDeviceState.Charging || mainBattery.state == UPowerDeviceState.PendingCharge)
    readonly property double criticalLevel: 0.2
    readonly property bool full: mainBattery != null && mainBattery.state == UPowerDeviceState.FullyCharged

    readonly property bool hasLaptopBattery: mainBattery != null && (mainBattery.isLaptopBattery || (mainBattery.type == UPowerDeviceType.Battery && mainBattery.isPresent))

    readonly property UPowerDevice mainBattery: UPower.devices.values.find(device => device.isLaptopBattery) || UPower.displayDevice
    readonly property double percentage: mainBattery ? mainBattery.percentage : 0

    function getBatteryColor() {
        if (root.charging || root.full) {
            return Colors.green;
        } else if (root.percentage <= root.criticalLevel) {
            return Colors.red;
        } else if (root.percentage <= 0.4) {
            return Colors.yellow;
        }
        return Colors.green;
    }

    function getBatteryIcon() {
        if (root.charging) {
            return "󰂄";
        }
        const icons = ["󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"];
        const index = Math.max(0, Math.min(icons.length - 1, Math.ceil(root.percentage * 10) - 1));
        return icons[index];
    }

    function getBatteryPercentage(device) {
        if (!device) {
            return 0;
        }
        return Math.round(device.percentage * 100);
    }

    function getBatteryText() {
        return getBatteryIcon() + " " + getBatteryPercentage(root.mainBattery) + "%";
    }

    function getChargingRateFormat() {
        if (!root.mainBattery) {
            return "";
        }
        const rate = Math.abs(root.mainBattery.changeRate);
        if (rate < 0.05) {
            return root.full ? "Fully charged" : "Idle";
        }
        return (root.charging ? "Charging at " : "Discharging at ") + rate.toFixed(1) + "W";
    }

    function getMainBatteryInfo() {
        const battery = root.mainBattery;
        if (!battery) {
            return {
                "name": "none",
                "energy": "0.0",
                "capacity": "0.0",
                "time": 0
            };
        }
        return {
            "name": battery.model || "BAT",
            "energy": battery.energy.toFixed(1),
            "capacity": battery.energyCapacity.toFixed(1),
            "time": root.charging ? battery.timeToFull : battery.timeToEmpty
        };
    }

    function getTimeFormat() {
        if (!root.mainBattery) {
            return "";
        }
        if (root.full) {
            return "Fully charged";
        }
        const seconds = root.charging ? root.mainBattery.timeToFull : root.mainBattery.timeToEmpty;
        if (!(seconds > 0)) {
            return root.charging ? "Calculating time to full" : "Calculating time remaining";
        }
        const time = secondsToTime(seconds);
        const text = time.hours > 0 ? time.hours + "h " + time.minutes + "m" : time.minutes + "m";
        return root.charging ? text + " until full" : text + " remaining";
    }

    function secondsToTime(seconds) {
        seconds = Math.max(0, Math.floor(Number(seconds) || 0));
        return {
            "hours": Math.floor(seconds / 3600),
            "minutes": Math.floor((seconds % 3600) / 60)
        };
    }
}
