import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "../../services"
Column {
    id: root
    spacing: 4
    signal dismissed()
    readonly property var outputs: Pipewire.nodes.values.filter(n => n.audio && !n.isStream && n.isSink)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isStream && !n.isSink)
    PwObjectTracker { objects: root.streams.concat(root.outputs) }
    LevelControl { glyph: Audio.muted?'󰝟':''; value: Audio.volume; step: PanelOptions.volumeStep; onAdjust: value => Audio.setVolume(value) }
    ControlText { text: 'Устройство вывода' }
    Repeater {
        model: root.outputs
        ControlButton {
            required property var modelData
            selected: Audio.sink===modelData
            label: (selected?'●  ':'   ')+(modelData.description || modelData.name)
            onTapped: Pipewire.preferredDefaultAudioSink=modelData
        }
    }
    ControlText { text:'Вход · '+(Audio.source?.description || 'Нет микрофона') }
    ControlButton {
        visible: !!Audio.source; label: Audio.source?.audio?.muted?'   Включить микрофон':'   Отключить микрофон'
        onTapped: Audio.source.audio.muted=!Audio.source.audio.muted
    }
    LevelControl {
        visible: !!Audio.source; glyph:''; value:(Audio.source?.audio?.volume || 0)*100; step:PanelOptions.volumeStep
        onAdjust: n => Audio.source.audio.volume=n/100
    }
    ControlText { text:root.streams.length?'Приложения':'Нет активных потоков' }
    Repeater {
        model: root.streams
        Column {
            id: stream
            required property var modelData
            width: parent.width
            ControlButton {
                label: (stream.modelData.audio?.muted?'󰝟   ':'')+(stream.modelData.properties?.['application.name'] || stream.modelData.description || stream.modelData.name)
                onTapped: stream.modelData.audio.muted=!stream.modelData.audio.muted
            }
            LevelControl {
                glyph: ''; value:(stream.modelData.audio?.volume || 0)*100; step: PanelOptions.volumeStep
                onAdjust: v => stream.modelData.audio.volume=v/100
            }
        }
    }
    ControlButton { label:'Расширенные настройки  ↗'; onTapped: {root.dismissed(); Quickshell.execDetached(['pavucontrol'])} }
}
