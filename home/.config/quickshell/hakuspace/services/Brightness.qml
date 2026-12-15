pragma Singleton
import QtQuick
import Quickshell.Io
import "."

QtObject {
    id: root
    property int subscribers: 0
    property int level: -1
    property bool pendingFeedback: false
    readonly property var queuedCommands: []
    readonly property bool actionBusy: action.running || writeDelay.running
    property int target: -1
    property int maximum: 0
    property string device: ''
    signal userInteracted()
    signal userChanged()
    function acquire() { if (++subscribers === 1) refresh() }
    function release() { subscribers = Math.max(0,subscribers-1) }
    function refresh() { if (device) current.reload() }
    function update() {
        if (maximum && !actionBusy && target < 0) {
            let val = parseInt(current.text())
            if (isFinite(val)) level = Math.round(val * 100 / maximum)
        }
    }
    function setLevel(value) {
        if (!device) return
        level = Math.max(1,Math.min(100,Math.round(value)))
        target = level
        if (!action.running && !writeDelay.running) writeDelay.start()
    }
    function change(command) {
        if (!device) return
        userInteracted(); pendingFeedback = true
        setLevel(level + (command.endsWith('+') ? 1 : -1) * PanelOptions.lightStep)
    }
    property Process discover: Process {
        command: ["brightnessctl", "-c", "backlight", "-m", "info"]
        running: true
        stdout: SplitParser { onRead: line => {
            let parts = line.trim().split(',')
            if (parts.length >= 5 && !root.device && /^[a-zA-Z0-9._:-]+$/.test(parts[0])) {
                root.maximum = Number(parts[4]); root.level = parseInt(parts[3]); root.device = parts[0]
            }
        } }
    }
    property FileView current: FileView {
        path: root.device ? '/sys/class/backlight/'+root.device+'/brightness' : ''
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.update()
    }
    property Timer writeDelay: Timer {
        interval: 16
        onTriggered: {
            action.command = ['brightnessctl','-d',root.device,'-n2','set',root.target+'%']
            root.target = -1; action.running = true
        }
    }
    property Process action: Process {
        onExited: code => {
            if (root.target >= 0) { writeDelay.start(); return }
            root.refresh()
            if (root.pendingFeedback && !code) root.userChanged()
            root.pendingFeedback = false
        }
    }
}
