pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

QtObject {
    id: root
    property var data: ({})
    function num(k, fallback, low, high) {
        let n = data[k]
        return typeof n === 'number' && isFinite(n) ? Math.min(high,Math.max(low,Math.round(n))) : fallback
    }
    readonly property int duration: num('motion', HAnimation.effects, 60, 500)
    readonly property int quick: num('quickMotion',145,80,360)
    readonly property int toast: num('noticeMotion',120,70,320)
    readonly property int delay: num('hoverDelay', 150, 100, 180)
    readonly property int leave: num('hideDelay', 260, 200, 300)
    readonly property int pad: num('padding', 14, 8, 24)
    readonly property int icon: num('iconSize', ScreenGeometry.leftIconSize + 2, 14, 26)
    readonly property int volumeStep: num('volumeStep',2,1,10)
    readonly property int lightStep: num('brightnessStep',2,1,10)
    readonly property real alpha: num('opacity',100,75,100)/100
    signal layoutFeedback(string code)
    signal levelFeedback(string kind)
    property bool controlOpen: false
    property bool runningOpen: false
    property FileView reader: FileView {
        path: Quickshell.env('HOME') + '/hakucfg/hikai/panel.jsonc'
        watchChanges: true
        onFileChanged: reload()
        onTextChanged: {
            try {
                let obj = JSON.parse(text().split('\n').filter(l => !l.trim().startsWith('//')).join('\n'))
                if (obj && typeof obj === 'object' && !Array.isArray(obj)) root.data = obj
            } catch (_) { console.warn('Проверьте синтаксис panel.jsonc') }
        }
    }
}
