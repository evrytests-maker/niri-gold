import QtQuick
import Quickshell.Io
import "../../services"
Column {
    id: root
    property bool expanded
    property bool active: false
    property bool failed: false
    property int kelvin: PanelOptions.num('nightKelvin',4200,2500,6500)
    property string script: Env.binDir+'/hikai-night'
    spacing: 5
    LevelControl { glyph: Brightness.level>65?'󰃠':Brightness.level>30?'󰃟':'󰃞'; value:Brightness.level; minimum:1; step:PanelOptions.lightStep; onAdjust: n => Brightness.setLevel(n) }
    ControlButton {
        visible: root.expanded; selected: root.active; enabled: !apply.running
        label: root.active?'   Ночной свет  ·  выключить':'   Включить ночной свет'
        onTapped: { settle.stop(); root.run(root.active?'--off':'--on') }
    }
    ControlText { visible:root.expanded; text:'Температура ночного света' }
    LevelControl {
        visible:root.expanded; glyph:''; unit:' К'; minimum:2500; maximum:6500; value:root.kelvin; step:100
        onAdjust: n => { root.kelvin=100*Math.round(n/100); settle.restart() }
    }
    ControlText { visible:root.failed; text:'Не удалось переключить ночной свет' }
    function run(mode) {
        if (apply.running) { settle.restart(); return }
        apply.command=[script,mode,String(kelvin)];apply.running=true
    }
    Timer { id:settle; interval:320; onTriggered: root.run('--restore') }
    Process {
        id: apply
        onExited: code => {root.failed=code!==0; check.running=true}
    }
    Process {
        id:check; command:[root.script,'--status']
        stdout: SplitParser { onRead: line => {
            let parts=line.split(' ');root.active=parts[0]==='1'
            if (!settle.running && Number(parts[1])) root.kelvin=Number(parts[1])
        } }
    }
    onExpandedChanged: if (expanded) check.running=true
    Component.onCompleted: if (expanded) check.running=true
}
