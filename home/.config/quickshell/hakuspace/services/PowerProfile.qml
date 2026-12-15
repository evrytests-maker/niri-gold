pragma Singleton
import QtQuick
import Quickshell.Io
import Quickshell.Services.UPower

QtObject {
    id: root
    property string profile: ''
    property var available: []
    property string error: ''
    property string requested: ''
    readonly property var names: ({
        'power-saver': 'Энергосбережение',
        balanced: 'Сбалансированный',
        performance: 'Производительность'
    })
    function label(value) { return names[value] || 'Не определён' }
    function acquire() { if (!available.length) refresh() }
    function release() {}
    function refresh() { update.restart() }
    function choose(value) {
        if (!available.includes(value) || action.running) return
        error = ''
        actionFailed = false
        requested = value
        action.command = ['powerprofilesctl', 'set', value]
        action.running = true
    }
    function cycle() {
        if (available.length) choose(available[(available.indexOf(profile) + 1) % available.length])
    }
    function unavailable() {
        available = []
        profile = ''
        requested = ''
        error = 'Проверьте power-profiles-daemon и powerprofilesctl'
    }
    // External changes (including AC events) must update every open control.
    property Connections sourceWatch: Connections {
        target: UPower
        function onOnBatteryChanged() { root.refresh() }
    }
    property Connections profileWatch: Connections {
        target: PowerProfiles
        function onProfileChanged() { root.refresh() }
    }
    property Timer update: Timer {
        interval: 100
        onTriggered: {
            if (query.running || action.running) restart()
            else query.running = true
        }
    }
    Component.onCompleted: refresh()
    property Process query: Process {
        command: ['powerprofilesctl', 'list']
        onExited: code => { if (code) root.unavailable() }
        stdout: StdioCollector {
            onStreamFinished: {
                // Discard snapshots taken before a click or an external change.
                if (action.running || update.running) return
                const current = text.match(/^\s*\*\s+([\w-]+):/m)
                if (!current) { root.unavailable(); return }
                const profiles = Object.keys(root.names).filter(v => text.includes(v + ':'))
                if (profiles.join() !== root.available.join()) root.available = profiles
                root.profile = current[1]
                if (root.requested) {
                    root.error = root.requested === root.profile ? '' : 'Система не применила профиль'
                    root.requested = ''
                } else if (!root.actionFailed) root.error = ''
                root.actionFailed = false
            }
        }
    }
    property bool actionFailed: false
    property Process action: Process {
        stderr: StdioCollector { id: diagnostics }
        onExited: code => {
            root.actionFailed = code !== 0
            if (root.actionFailed) {
                root.requested = ''
                root.error = diagnostics.text.includes('/boost')
                    ? 'Boost заблокирован. Проверьте другие службы питания.'
                    : 'Не удалось сменить профиль питания'
            }
            root.refresh()
        }
    }
}
