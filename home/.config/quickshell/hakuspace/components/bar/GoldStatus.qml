import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "../flare" as Flare
import Quickshell.Services.UPower
import "../../services"
import ".." as Common

Column {
    id: rail
    required property var trayController
    required property var host
    required property var output
    property int gap: 5
    spacing: gap
    readonly property var battery: UPower.displayDevice
    readonly property int capacity: battery ? Math.round(battery.percentage * 100) : 0
    readonly property var net: Network.state
    readonly property var modules: {
        let keys=['wifi','brightness','volume','battery']
        let cfg=PanelOptions.data.modules
        return Array.isArray(cfg)?cfg.filter((k,i)=>keys.includes(k) && cfg.indexOf(k)===i):keys
    }
    Component.onCompleted: { host.quickStrip=strip; Brightness.acquire(); Audio.acquire() }

    property Item anchorButton: null
    property bool expanded: false
    property string detailKey: ''
    property real detailY: 0
    property bool moonOn: false
    FileView {
        id:nightState
        path: Quickshell.env('HOME')+'/.local/state/hakuspace/state/[system].nightlight.enabled'
        watchChanges:true
        onFileChanged:reload()
        onLoaded:rail.moonOn=text().trim()==='1'
    }
    function toggleMoon() { Quickshell.execDetached([Env.binDir+'/hikai-night']) }
    property bool shown: false
    property string page: ''
    property Item waiting: null
    function close() { keyExpiry.stop(); openDelay.stop(); leave.stop(); shown=false; expanded=false; waiting=null }
    function open(item, full) {
        keyExpiry.stop();openDelay.stop();leave.stop()
        if (LockState.locked) return
        if (UiState.activePanel==='notifications' && full) UiState.closeNotifications()
        if (UiState.activePanel) return
        if (shown && full && expanded && page===item.key) {close();return}
        TooltipManager.dismiss()
        anchorButton=item
        if (full) {
            detailKey=item.key
            detailY=item.mapToItem(null,0,item.height/2).y
        }
        expanded=full; page=item.key; shown=true
        if (full) focusScope.forceActiveFocus()
    }
    onShownChanged: PanelOptions.controlOpen=shown
    onModulesChanged: close()
    onVisibleChanged: if (!visible) close()
    Component.onDestruction: { PanelOptions.controlOpen=false; Brightness.release();Audio.release() }
    Connections { target: UiState; function onActivePanelChanged(){if (UiState.activePanel) rail.close()} }
    Connections { target: LockState; function onLockedChanged(){if (LockState.locked) rail.close()} }
    Connections { target: PanelOptions; function onRunningOpenChanged(){if (PanelOptions.runningOpen) rail.close()} }
    Timer { id:openDelay; interval:PanelOptions.num("quickDelay",65,0,180); onTriggered: if (rail.waiting?.hovered && !rail.expanded) rail.open(rail.waiting,false) }
    Timer { id:leave; interval:PanelOptions.leave; onTriggered: if (!keyExpiry.running && !rail.holding && !over.hovered && !rail.expanded) rail.close() }
    // Клавиши Fn не создают новую поверхность и не забирают фокус.
    // Повторное нажатие продлевает показ; курсор и захват мыши удерживают ползунок.
    readonly property bool holding: quickLevel.dragging || inlineOver.hovered || !!anchorButton?.hovered
    Timer {
        id:keyExpiry
        interval:PanelOptions.num('keyHideDelay',1400,400,5000)
        onTriggered: if (!rail.holding && !rail.expanded) rail.close()
    }
    function feedback(kind) {
        if (LockState.locked || quickLevel.dragging) return
        const key = kind==='microphone' ? 'volume' : kind
        const index = modules.indexOf(key)
        const item = index<0 ? null : indicators.itemAt(index)
        // Не закрываем открытое меню, особенно форму пароля.
        if (expanded || UiState.activePanel || !visible || !item || !item.visible) {
            CenterState.show(key)
            return
        }
        open(item,false)
        page=kind
        keyExpiry.restart()
    }
    Connections {
        target:PanelOptions
        function onLevelFeedback(kind) { rail.feedback(kind) }
    }
    Repeater {
        id:indicators
        model:rail.modules
        delegate: Common.TopModule {
            id:button
            required property string modelData
            readonly property string key:modelData
            objectName:'status-'+key
            visible:key!=='battery' || !!rail.battery?.isPresent
            width: ScreenGeometry.leftBarWidth
            hoverAxis:'vertical'
            iconFontSize:PanelOptions.icon
            color: hovered ? Theme.accent : 'transparent'
            foregroundColor:hovered ? Theme.onAccentColor : Theme.accent
            radius: Math.round(ScreenGeometry.leftVisualSize * 0.38)
            icon: {
                switch (key) {
                case 'wifi':return rail.net.connected ? Network.glyph(rail.net.level) : rail.net.wired ? '󰈀' : '󰤭'
                case 'brightness':return rail.moonOn?'':['','','','','','','','',''][Math.max(0,Math.min(8,Math.round(Brightness.level*0.08)))]
                case 'volume':return Audio.muted ? '󰝟' : Audio.volume>60 ? '' : Audio.volume>25?'':''
                default:return rail.battery?.state===1?'󰂄':['󰂎','󰁺','󰁻','󰁼','󰁽','󰁾','󰁿','󰂀','󰂁','󰂂','󰁹'][Math.max(0,Math.min(10,Math.round(rail.capacity/10)))]
                }
            }
            onHoveredChanged: {
                if (rail.expanded || !rail.visible) return
                if (hovered) {
                    if (rail.anchorButton===button) leave.stop()
                    if (key!=='wifi') { rail.waiting=button;openDelay.restart() }
                } else {
                    if (rail.waiting===button) openDelay.stop()
                    if (rail.anchorButton===button && rail.shown) leave.restart()
                }
            }
            onClicked: {
                if(key==='volume') Audio.toggle()
                else if (key==='brightness') rail.open(button,false)
                else rail.open(button,true)
            }
            onRightClicked: {
                if (key==='wifi') {rail.close();Quickshell.execDetached(['nm-connection-editor'])}
                else if (key==='brightness') rail.open(button,false)
                else rail.open(button,true)
            }
            onScrolled: delta => {
                let sign=delta>0?1:-1
                if(key==='brightness') Brightness.setLevel(Brightness.level+sign*PanelOptions.lightStep)
                if(key==='volume') Audio.setVolume(Audio.volume+sign*PanelOptions.volumeStep)
            }
        }
    }
    // Быстрая регулировка — часть поверхности самой панели, без второго окна.
    Item {
        id: strip
        parent: rail.host.contentItem
        z: 2
        property string key: ''
        readonly property bool active: rail.shown && !rail.expanded
        onActiveChanged: if (active) key=rail.page
        Connections { target: rail; function onPageChanged() {if (strip.active) strip.key=rail.page} }
        property real progress: active ? 1 : 0
        Behavior on progress { NumberAnimation { duration: PanelOptions.quick; easing.type:Easing.OutCubic } }
        enabled: active; visible:progress>0 && rail.visible
        width: Math.round(Math.min(rail.host.width-ScreenGeometry.leftBarWidth,PanelOptions.num('sliderWidth',256,245,420))*progress)
        readonly property int ear: 11
        readonly property int coreHeight: Math.round(ScreenGeometry.leftBarWidth-4)
        height:coreHeight+ear*2
        x: rail.host.width-ScreenGeometry.leftBarWidth-width
        y: Math.round(popup.buttonY-height/2)
        Behavior on y { enabled:strip.active && strip.progress===1; NumberAnimation { duration:100; easing.type:Easing.OutCubic } }
        clip:true
        // Отражается только силуэт. Кнопки и дорожка используют физические координаты.
        Flare.FlareSurface {
            attach:Flare.FlareHost.Left; x:strip.width
            start:strip.ear;end:strip.height-strip.ear;currentHeight:strip.width
            bounds:({start:0,end:strip.height});r:strip.ear;rf:strip.ear;bottomRadius:Theme.radius
            transform:Matrix4x4 {matrix:Qt.matrix4x4(0,-1,0,0,1,0,0,0,0,0,1,0,0,0,0,1)}
            surfaceColor:Theme.surface
        }
        HoverHandler {id:inlineOver; onHoveredChanged: {if (hovered) leave.stop();else if(strip.active) leave.restart()} }
        LevelControl {
            id:quickLevel
            x:8; anchors.verticalCenter:parent.verticalCenter
            width:PanelOptions.num('sliderWidth',256,245,420)-22
            visible:strip.key!=='battery';opacity:strip.progress
            readonly property bool light:strip.key==='brightness'
            readonly property bool mic:strip.key==='microphone'
            glyph: light?'':mic?(Audio.source?.audio?.muted?'':''):Audio.muted?'󰝟':''
            glyphButton:true
            highlighted:light?rail.moonOn:mic?!!Audio.source?.audio?.muted:Audio.muted
            onGlyphClicked:{if(light) rail.toggleMoon();else if(mic) {if(Audio.source?.audio)Audio.source.audio.muted=!Audio.source.audio.muted} else Audio.toggle()}
            onDraggingChanged: if (!dragging && !inlineOver.hovered && !rail.anchorButton?.hovered) leave.restart()
            value: light?Brightness.level:mic?Math.round((Audio.source?.audio?.volume || 0)*100):Audio.volume
            minimum:light?1:0;step:light?PanelOptions.lightStep:PanelOptions.volumeStep
            onAdjust:n=>{if(light) Brightness.setLevel(n); else if(mic) {if(Audio.source?.audio)Audio.source.audio.volume=n/100} else Audio.setVolume(n)}
        }
        ControlText {
            x:18; width:PanelOptions.num('sliderWidth',256,245,420)-25
            anchors.verticalCenter:parent.verticalCenter;visible:strip.key==='battery';opacity:strip.progress
            maximumLineCount:1;elide:Text.ElideRight
            readonly property int time:rail.battery?.state===1?rail.battery?.timeToFull || 0:rail.battery?.timeToEmpty || 0
            text: rail.capacity+'%   '+(rail.battery?.state===1?'Зарядка · ':'')+(time>0?Math.floor(time/3600)+' ч '+Math.floor(time%3600/60)+' м  ':'')+Math.abs(rail.battery?.changeRate || 0).toFixed(1)+' Вт'
        }
    }
    PanelWindow {
        id:popup
        screen:rail.output
        readonly property real buttonY: rail.anchorButton ? rail.anchorButton.mapToItem(null,0,rail.anchorButton.height/2).y : 100
        readonly property int bodyWidth: PanelOptions.num('menuWidth',370,310,510)
        property real reveal: rail.expanded?1:0
        Behavior on reveal { NumberAnimation { duration:PanelOptions.duration; easing.bezierCurve:HAnimation.effectsCurve } }
        anchors {right:true;top:true;bottom:true;left:true}
        margins.right: Math.round(ScreenGeometry.leftBarWidth)
        color:'transparent'; visible: !!rail.output && (rail.expanded || reveal>0)
        exclusionMode:ExclusionMode.Ignore; exclusiveZone:0
        WlrLayershell.layer:WlrLayer.Overlay
        WlrLayershell.namespace:'hakuspace-controls'
        WlrLayershell.keyboardFocus:rail.expanded ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        mask:Region {
            x:rail.expanded?0:popup.width-popup.bodyWidth; y:rail.expanded?0:card.y
            width:!rail.shown?0:rail.expanded?popup.width:0
            height:rail.expanded?popup.height:card.height
        }
        MouseArea { anchors.fill:parent; enabled:rail.expanded; acceptedButtons:Qt.AllButtons; onPressed:rail.close() }
        FocusScope {
            id:focusScope; anchors.fill:parent; focus:true
            Keys.onEscapePressed: rail.close()
            Rectangle {
                id:card
                x:parent.width-Math.round(width*popup.reveal)
                y:Math.round(Math.max(8,Math.min(parent.height-height-8,rail.detailY-PanelOptions.pad-20)))
                width:popup.bodyWidth
                height:Math.min(Math.max(1,parent.height-16),PanelOptions.num('maxHeight',650,300,900),body.implicitHeight+2*PanelOptions.pad)
                Behavior on height {NumberAnimation{duration:PanelOptions.duration;easing.type:Easing.OutCubic}}
                radius:Theme.largeRadius;topRightRadius:0;bottomRightRadius:0
                opacity:popup.reveal; color:Qt.alpha(Theme.surface,PanelOptions.alpha)
                HoverHandler {id:over;onHoveredChanged: {if (hovered) leave.stop();else if (!rail.expanded && rail.shown) leave.restart()} }
                MouseArea { anchors.fill:parent; acceptedButtons:Qt.AllButtons }
                Flickable {
                    id:scroll
                    anchors.fill:parent;anchors.margins:PanelOptions.pad
                    contentHeight:body.implicitHeight; clip:true;boundsBehavior:Flickable.StopAtBounds
                    interactive:contentHeight>height
                    Column {
                        id:body; width:scroll.width; spacing:6
                        Item {
                            visible:rail.detailKey==='volume'
                            width:parent.width; height:36
                            ControlText {
                                heading:true;anchors.verticalCenter:parent.verticalCenter
                                text:'Звук'
                            }
                            ControlButton {width:34;height:36;anchors.right:parent.right;label:'×';onTapped:rail.close()}
                        }
                        Loader {
                            id:loader; width:parent.width; active:popup.visible
                            sourceComponent:rail.detailKey==='wifi'?network:rail.detailKey==='battery'?power:audio
                            onLoaded:{scroll.contentY=0; enter.restart()}
                            NumberAnimation {id:enter;target:loader;property:'opacity';from:0.45;to:1;duration:PanelOptions.quick}
                        }
                    }
                }
            }
        }
    }
    Component {id:network; WifiMenu {onRevealInput:scroll.contentY=0} }
    Component {id:power; BatteryMenu {battery:rail.battery} }
    Component {id:audio; MixerMenu {onDismissed:rail.close()} }
}
