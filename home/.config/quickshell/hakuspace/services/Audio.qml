pragma Singleton
import QtQuick
import Quickshell.Services.Pipewire
import "."

QtObject {
    id: root
    property int subscribers: 0
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    property PwObjectTracker tracker: PwObjectTracker { objects: [root.sink,root.source].filter(Boolean) }
    readonly property int volume: sink?.audio ? Math.round(sink.audio.volume*100) : -1
    readonly property bool muted: !!sink?.audio?.muted
    readonly property bool actionBusy: false
    readonly property bool pendingFeedback: false
    readonly property var queuedCommands: []
    signal userInteracted()
    signal userChanged()
    function acquire() { ++subscribers }
    function release() { subscribers = Math.max(0,subscribers-1) }
    function refresh() {} // PipeWire сообщает об изменениях, включая клавиши XF86.
    function setVolume(percent) {
        if (sink?.audio) sink.audio.volume = Math.max(0,Math.min(100,percent))/100
    }
    function toggle() { if (sink?.audio) sink.audio.muted = !sink.audio.muted }
    // Совместимость с существующими level IPC и SettingsGroup, без запуска shell.
    function change(command) {
        if (!sink?.audio) return
        userInteracted()
        if (command.includes('set-mute')) toggle()
        else setVolume(volume + (command.endsWith('+') ? 1 : -1)*PanelOptions.volumeStep)
        userChanged()
    }
}
