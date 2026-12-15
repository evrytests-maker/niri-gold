import QtQuick
import Quickshell
import "../../services"
Column {
    id: root
    signal revealInput()
    spacing: 4
    readonly property var net: Network.state
    property var selected: null
    onNetChanged: if (!net.enabled) {password.clear();selected=null}
    property string confirm: ''
    Component.onCompleted: Network.send({op:'view',show:true})
    Component.onDestruction: Network.send({op:'view',show:false})
    function connectNow() {
        if (!selected) return
        Network.send({op:'join',path:selected.path,secret:password.text})
        password.clear(); selected=null
    }
    property bool details: false
    property bool savedOpen: false
    Item {
        width:parent.width; height:40
        ControlText {width:parent.width-96;heading:true;anchors.verticalCenter:parent.verticalCenter;text:root.net.busy?'Подключение…':root.net.available?'Wi-Fi':'Нет адаптера Wi-Fi'}
        MenuAction {
            width:42; anchors.right:toggle.left; anchors.rightMargin:5; visible:!!root.net.enabled
            text:'󰑐'; Accessible.name:'Обновить сети'; onClicked:Network.send({op:'scan'})
        }
        MenuAction {
            id:toggle
            anchors.verticalCenter:parent.verticalCenter; anchors.right:parent.right
            width:42; height:22; radius:height/2; visible:!!root.net.available
            filled:!!root.net.enabled
            idleColor:filled?Theme.accent:Qt.alpha(Theme.accent,0.2)
            Accessible.name:'Wi-Fi'; Accessible.checkable:true; Accessible.checked:filled
            onClicked:Network.send({op:'toggle',enabled:!root.net.enabled})
            Rectangle {
                width:16; height:16; radius:8; y:3; x:toggle.filled?23:3
                color:toggle.filled || toggle.hovered?Theme.onAccentColor:Theme.accent
                Behavior on color {ColorAnimation{duration:toggle.transitionDuration}}
                Behavior on x { NumberAnimation {duration:PanelOptions.quick;easing.type:Easing.OutCubic} }
            }
        }
    }
    ControlText {visible:!!text; text:root.net.error||'';color:Theme.warm}
    ControlText {visible:!!root.net.enabled && !(root.net.networks||[]).length;text:'Нет доступных сетей'}
    Column {
        visible: !!root.selected; width: parent.width; spacing: 4
        ControlText { text:'Пароль · '+(root.selected?.name || '') }
        Rectangle {
            width: parent.width; height: 38; radius: Theme.radius; color: Qt.alpha(Theme.accent,0.1)
            TextInput {
                id: password; anchors.fill: parent; anchors.margins: 8; clip: true
                echoMode: TextInput.Password; passwordMaskDelay: 0; maximumLength: 64
                inputMethodHints: Qt.ImhHiddenText | Qt.ImhNoPredictiveText | Qt.ImhSensitiveData
                color: Theme.fg; font.family: Theme.fontFamily; font.pixelSize: 14
                onAccepted: root.connectNow()
            }
        }
        Row {
            width: parent.width
            MenuAction { width: parent.width/2; label:'Подключить'; onClicked: root.connectNow() }
            MenuAction { width: parent.width/2; label:'Отмена'; onClicked: {password.clear();root.selected=null} }
        }
    }
    Repeater {
        model: root.details ? (root.net.devices || []).filter(d=>d.kind==='Ethernet' || d.kind==='Wi-Fi') : []
        ControlText {
            required property var modelData
            text: modelData.kind+'  '+(modelData.ip || 'Без IPv4')+(modelData.speed?'  ·  '+modelData.speed+' Мбит/с':'')
        }
    }
    HakuActionList {
        visibleItems: {
            const rows = []
            const net = root.net
            if (net.wired) rows.push({kind:'wired', icon:'󰈀', label:'Ethernet', endMark:''})
            const rank = n => n.active ? 0 : n.saved ? 1 : 2
            const networks = (net.networks || []).slice().sort((a,b) => rank(a)-rank(b) || b.level-a.level)
            for (const n of networks) {
                rows.push({kind:'network', network:n, icon:Network.glyph(n.level), label:n.name,
                    endMark:(n.active ? '  ' : n.secure ? '  ' : '') + n.level + '%'})
                if (n.active && root.details) rows.push({kind:'disconnect', label:'Отключиться'})
            }
            if (net.saved?.length) {
                rows.push({kind:'saved', icon:root.savedOpen ? '' : '', label:'Сохранённые сети'})
                if (root.savedOpen) for (const n of net.saved) {
                    rows.push({kind:'forget', path:n.path,
                        label:(root.confirm===n.path ? 'Подтвердить удаление: ' : 'Забыть: ') + n.name})
                }
            }
            return rows
        }
        onActivate: entry => {
            switch (entry.kind) {
            case 'wired': root.details=!root.details; break
            case 'disconnect': Network.send({op:'disconnect'}); break
            case 'saved': root.savedOpen=!root.savedOpen; root.confirm=''; break
            case 'forget':
                if (root.confirm===entry.path) { Network.send({op:'forget',path:entry.path}); root.confirm='' }
                else root.confirm=entry.path
                break
            case 'network':
                const n=entry.network
                if (n.active) {root.details=!root.details;return}
                if (root.net.busy) return
                password.clear(); root.selected=n
                if (n.auth==='other' || !n.secure || n.auth==='owe' || (n.saved && !root.net.error)) root.connectNow()
                else {password.forceActiveFocus();root.revealInput()}
                break
            }
        }
    }
}
