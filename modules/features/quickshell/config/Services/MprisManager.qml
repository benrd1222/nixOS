pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    property MprisPlayer defaultPlayer: Mpris.players.values[0] || null
    readonly property string trackArtist: defaultPlayer ? (defaultPlayer.trackArtist || "") : ""
    readonly property string trackTitle: defaultPlayer ? (defaultPlayer.trackTitle || "") : ""

    // Seconds -> "m:ss" or "h:mm:ss"
    function formatTime(seconds) {
        seconds = Math.max(0, Math.floor(Number(seconds) || 0));
        const h = Math.floor(seconds / 3600);
        const m = Math.floor((seconds % 3600) / 60);
        const s = String(seconds % 60).padStart(2, "0");
        if (h > 0) {
            return h + ":" + String(m).padStart(2, "0") + ":" + s;
        }
        return m + ":" + s;
    }

    function getPlaying() {
        if (!defaultPlayer) {
            return false;
        }
        return defaultPlayer.playbackState == MprisPlaybackState.Playing;
    }

    // 0..1, or 0 when the player does not report a length.
    function getProgress() {
        if (!defaultPlayer || !(defaultPlayer.length > 0)) {
            return 0;
        }
        return Math.max(0, Math.min(1, defaultPlayer.position / defaultPlayer.length));
    }

    function getTimeString() {
        if (!defaultPlayer) {
            return "";
        }
        return formatTime(defaultPlayer.position) + "/" + formatTime(defaultPlayer.length);
    }

    function prev() {
        if (defaultPlayer && defaultPlayer.canGoPrevious) {
            defaultPlayer.previous();
        }
    }

    function skip() {
        if (defaultPlayer && defaultPlayer.canGoNext) {
            defaultPlayer.next();
        }
    }
}
