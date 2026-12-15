pragma Singleton
import QtQuick
import Quickshell.Io
import "."
QtObject {
    id: root
    property var state: ({})
    function send(data) {
        if (client.running) { client.write(JSON.stringify(data)+'\n') }
    }
    function glyph(n) { return n>75?'󰤨':n>50?'󰤥':n>25?'󰤢':'󰤟' }
    property Process client: Process {
        command: [Env.binDir+'/hikai-network']
        stdinEnabled: true; running: true
        stdout: SplitParser { onRead: line => { try { root.state = JSON.parse(line) } catch (_) {} } }
        onExited: root.state = { error:'Нет связи с NetworkManager' }
    }
}
