import QtQuick
import QtQuick.Controls as QQC
import Quickshell
import Quickshell.Services.UPower
import "../../services"
import "../motion" as Motion

Column {
    id:root
    required property var battery
    readonly property var pack:UPower.devices.values.find(d=>d.isLaptopBattery && d.isPresent)||battery
    readonly property bool charging:battery?.state===1
    readonly property int percent:Math.round((battery?.percentage || 0)*100)
    readonly property real seconds:charging ? battery?.timeToFull || 0 : battery?.timeToEmpty || 0
    property bool details:false
    spacing:4
    Component.onCompleted:PpdProfile.refresh()
    Row {
        width:parent.width; spacing:4
        MenuAction {
            width:parent.width-awake.width-4
            label:['Неизвестно','Зарядка','От батареи','Разряжен','Заряжен','Ожидание зарядки','Ожидание разрядки'][root.battery?.state || 0]
            icon:root.charging?'󰂄':root.percent>80?'󰁹':root.percent>40?'󰁾':'󰁻'
            endMark:root.percent+'%  '+(root.details?'':'');active:true
            onClicked:root.details=!root.details
        }
        Motion.MorphButton {
            id: awake
            objectName: "keep-awake"
            anchors.verticalCenter: parent.verticalCenter
            width: 30; height: 30; radius: 15
            text: ''; fontSize: 15
            selected: AppState.idleInhibited
            selectedOverridesHover: true
            idleColor: "transparent"
            hoverColor: Qt.alpha(Theme.accent, 0.15)
            pressedColor: Qt.alpha(Theme.accent, 0.27)
            selectedColor: "transparent"
            foregroundColor: Theme.fgDim
            hoverForegroundColor: Theme.accent
            pressedForegroundColor: selected ? Theme.onAccentColor : Theme.accent
            selectedForegroundColor: Theme.onAccentColor
            hoverScaleDelta: Theme.hakuMenuHoverScaleDelta
            pressScaleDelta: 0.14
            Rectangle {
                anchors.fill: parent
                radius: awake.radius
                color: Theme.accent
                scale: awake.selected ? 1 : 0
                Behavior on scale {
                    NumberAnimation {
                        duration: HAnimation.buttonSelectDuration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: HAnimation.buttonSelectCurve
                    }
                }
            }
            Accessible.role: Accessible.Button
            Accessible.name: 'Не гасить экран и не засыпать'
            Accessible.checkable: true; Accessible.checked: selected
            Accessible.onPressAction: clicked()
            onClicked: Quickshell.execDetached([Env.binDir+'/idle_inhibit.sh','--set',selected?'off':'on'])
            QQC.ToolTip.visible: hovered && !pressed
            QQC.ToolTip.delay: 500
            QQC.ToolTip.text: selected ? 'Без сна: включено' : 'Без сна: выключено'
        }
    }
    ControlText {
        visible:!!text;leftPadding:40;color:Theme.fgDim
        text:(root.seconds>0?Math.floor(root.seconds/3600)+' ч '+Math.floor(root.seconds%3600/60)+' мин  ':'')+(root.battery?.changeRate?Math.abs(root.battery.changeRate).toFixed(1)+' Вт':'')
    }
    ControlText {
        visible:root.details;leftPadding:40
        text:(root.pack?.healthSupported?'Здоровье: '+Math.round(root.pack.healthPercentage)+'%':'Здоровье: нет данных')+(root.pack?.energyCapacity?'  ·  '+root.pack.energyCapacity.toFixed(1)+' Вт·ч':'')
    }
    ControlText { heading:true; text:'Профиль питания'; visible:PpdProfile.available.length>0 }
    HakuActionList {
        visibleItems: PpdProfile.available.map(value => ({
            value: value,
            icon: ({'power-saver':'', balanced:'', performance:''})[value],
            label: PpdProfile.label(value),
            endMark: PpdProfile.profile === value ? '' : ''
        }))
        onActivate: entry => PpdProfile.choose(entry.value)
    }
    ControlText {visible:!!text;text:PpdProfile.error;color:Theme.warm}
}
