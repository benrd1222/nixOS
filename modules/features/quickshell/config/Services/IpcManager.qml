pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Shared UI state plus the commands other programs can send to the bar:
//
//   quickshell ipc call root toggleLauncher   (Mod+Space in Niri)
//   quickshell ipc call root tabletOn / tabletOff
//
Singleton {
    id: root

    property int focusState: WlrKeyboardFocus.None
    property bool launcherOpen: false
    property bool tabletMode: false

    function toggleLauncher() {
        if (root.logoutMenuOpen) {
            return;
        }
        root.launcherOpen = !root.launcherOpen;
    }

    IpcHandler {
        function tabletOff(): void {
            root.tabletMode = false;
        }

        function tabletOn(): void {
            root.tabletMode = true;
        }

        function toggleLauncher(): void {
            root.toggleLauncher();
        }

        target: "root"
    }
}
