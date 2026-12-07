pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Niri state for the bar. Replaces the original WorkspaceManager, which used
// Quickshell's built-in Hyprland module. Rather than depend on a Niri module,
// this follows `niri msg --json event-stream`: Niri prints one JSON object
// per line, starting with a full snapshot and then one line per change.
//
Singleton {
    id: root

    // Output that holds keyboard focus ("DP-1", "eDP-1", ...).
    property string focusedOutput: ""
    property bool overviewOpen: false

    // All workspaces, sorted by output then position.
    property var workspaces: []

    function _apply(list) {
        const sorted = list.slice().sort((a, b) => {
            if (a.output === b.output) {
                return a.idx - b.idx;
            }
            return (a.output || "") < (b.output || "") ? -1 : 1;
        });
        root.workspaces = sorted;
        const focused = sorted.find(w => w.is_focused);
        if (focused && focused.output) {
            root.focusedOutput = focused.output;
        }
    }

    function _handle(event) {
        if (event.WorkspacesChanged) {
            root._apply(event.WorkspacesChanged.workspaces);
        } else if (event.WorkspaceActivated) {
            // `id` became the active workspace on its output; if `focused`
            // is set it is also the one with keyboard focus.
            const id = event.WorkspaceActivated.id;
            const focused = event.WorkspaceActivated.focused;
            const target = root.workspaces.find(w => w.id === id);
            if (!target) {
                return;
            }
            root._apply(root.workspaces.map(w => {
                const copy = Object.assign({}, w);
                if (w.output === target.output) {
                    copy.is_active = w.id === id;
                }
                if (focused) {
                    copy.is_focused = w.id === id;
                }
                return copy;
            }));
        } else if (event.WorkspaceActiveWindowChanged) {
            const change = event.WorkspaceActiveWindowChanged;
            root._apply(root.workspaces.map(w => {
                if (w.id !== change.workspace_id) {
                    return w;
                }
                return Object.assign({}, w, {
                    "active_window_id": change.active_window_id
                });
            }));
        } else if (event.WorkspaceUrgencyChanged) {
            const change = event.WorkspaceUrgencyChanged;
            root._apply(root.workspaces.map(w => {
                if (w.id !== change.id) {
                    return w;
                }
                return Object.assign({}, w, {
                    "is_urgent": change.urgent
                });
            }));
        } else if (event.OverviewOpenedOrClosed) {
            root.overviewOpen = event.OverviewOpenedOrClosed.is_open;
        }
    }

    function action(args) {
        Quickshell.execDetached(["niri", "msg", "action"].concat(args));
    }

    // Workspace indexes are per output, so focus the output first.
    function focusWorkspace(workspace) {
        if (!workspace) {
            return;
        }
        if (workspace.output && workspace.output !== root.focusedOutput) {
            Quickshell.execDetached(["sh", "-c", 'niri msg action focus-monitor "$1" && niri msg action focus-workspace "$2"', "sh", workspace.output, String(workspace.idx)]);
        } else {
            root.action(["focus-workspace", String(workspace.idx)]);
        }
    }

		// fallback to show everywhere if the Niri ipc calls fail.
    function isFocused(output) {
        return root.focusedOutput === "" || root.focusedOutput === output;
    }

    function quit() {
        root.action(["quit", "--skip-confirmation"]);
    }

    function workspaceCountFor(output) {
        return root.workspacesFor(output).length;
    }

    // 0 = focused, 1 = visible on another screen, 2 = hidden
    function workspaceStateIndex(workspace) {
        if (workspace.is_focused) {
            return 0;
        } else if (workspace.is_active) {
            return 1;
        }
        return 2;
    }

    function workspacesFor(output) {
        return root.workspaces.filter(w => w.output === output);
    }

    Process {
        id: eventStream

        command: ["niri", "msg", "--json", "event-stream"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                if (line.trim() === "") {
                    return;
                }
                try {
                    root._handle(JSON.parse(line));
                } catch (error) {
                    console.warn("NiriService: could not parse event:", line, error);
                }
            }
        }

        onExited: reconnectTimer.restart()
    }

    Timer {
        id: reconnectTimer

        interval: 2000
        repeat: false

        onTriggered: eventStream.running = true
    }
}
