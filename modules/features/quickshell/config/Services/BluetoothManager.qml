pragma Singleton
import QtQuick
import QtQml.Models
import Quickshell
import Quickshell.Bluetooth

Singleton {
    id: root

    property bool anyConnected: root.defaultAdapter != null && root.defaultAdapter.devices.values.some(device => device.connected)
    property BluetoothAdapter defaultAdapter: Bluetooth.defaultAdapter || null
    property string defaultAdapterName: defaultAdapter ? defaultAdapter.adapterId : ""

    property BluetoothDevice lastConnectedDevice: null

    readonly property BluetoothDevice recentDevice: {
        const connected = root.getConnectedDevicesList();
        if (root.lastConnectedDevice && connected.indexOf(root.lastConnectedDevice) !== -1) {
            return root.lastConnectedDevice;
        }
        return connected.length > 0 ? connected[connected.length - 1] : null;
    }

    function getConnected() {
        return root.anyConnected;
    }

    function getConnectedDevicesList() {
        let devicesList = getDevicesList();
        if (!devicesList) {
            return [];
        }
        let connectedList = [];
        for (let device of devicesList) {
            if (device.connected == true) {
                connectedList.push(device);
            }
        }
        return connectedList;
    }

    function getDeviceText(device) {
        if (!device) {
            return undefined;
        }
        let deviceName = device.deviceName;
        let deviceIcon = getIcon(device.icon);
        let deviceMac = device.address;
        let hasBattery = device.batteryAvailable;
        let deviceBattery = deviceIcon;
        let deviceBatteryRaw = 0;
        if (hasBattery) {
            deviceBattery = Math.round(device.battery * 100);
            deviceBatteryRaw = device.battery;
        }

        return {
            "icon": deviceIcon,
            "name": deviceName,
            "mac": deviceMac,
            "hasBattery": hasBattery,
            "battery": deviceBattery,
            "batteryRaw": deviceBatteryRaw
        };
    }

    function getDevicesList() {
        if (!root.defaultAdapter) {
            return [];
        }
        return root.defaultAdapter.devices.values;
    }

    function getIcon(name) {
        const icons = {
            "audio-card": "󰓃",
            "audio-input-microphone": "󰍬",
            "audio-headphones": "󰋋",
            "audio-headset": "󰋋",
            "battery": "󰂀",
            "camera-photo": "󰄀",
            "computer": "󰌢",
            "input-keyboard": "󰌌",
            "input-mouse": "󰍽",
            "input-gaming": "󰊴",
            "phone": "󰏲"
        };

        return icons[name] || "󰂯";
    }

    function getRecentDeviceCaption() {
        const device = root.recentDevice;
        if (!device) {
            return "";
        }
        const name = device.deviceName || device.name || device.address;
        return device.batteryAvailable ? name + " · " + Math.round(device.battery * 100) + "%" : name;
    }

		// remember last to connect for hover functionality
    Instantiator {
        model: root.defaultAdapter ? root.defaultAdapter.devices : null

        delegate: Connections {
            id: deviceWatcher

            required property BluetoothDevice modelData

            function onConnectedChanged() {
                if (deviceWatcher.modelData.connected) {
                    root.lastConnectedDevice = deviceWatcher.modelData;
                }
            }

            target: deviceWatcher.modelData
        }
    }
}
