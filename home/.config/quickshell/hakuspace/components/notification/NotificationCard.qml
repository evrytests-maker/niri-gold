import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import "../../services"

Rectangle {
    id: root
    required property var record
    property bool compact: false
    signal keyboardInteraction()
    readonly property bool urgent: record.urgency === NotificationUrgency.Critical
    readonly property color accent: urgent ? Theme.warm : Theme.accent
    readonly property string sender: record.appName || 'Система'
    readonly property var sent: new Date(record.timestamp || Date.now())
    readonly property bool canOpen: !!senderWindow || (record.live && (record.actions || []).some(a => a.identifier === 'default'))
    implicitWidth: 394
    implicitHeight: Math.max(86, details.implicitHeight + 26)
    radius: Theme.radius
    color: Qt.alpha(accent, bodyMouse.containsMouse ? 0.13 : compact ? 0 : 0.055)
    property int heldKey: -1
    HoverHandler {
        id: hold
        onHoveredChanged: {
            if (hovered && root.compact) { root.heldKey=root.record.key; NotificationStore.hover(root.heldKey,true) }
            else if (root.heldKey>=0) { NotificationStore.hover(root.heldKey,false); root.heldKey=-1 }
        }
    }
    Component.onDestruction: if (heldKey>=0) NotificationStore.hover(heldKey,false)
    Behavior on color { ColorAnimation { duration: HAnimation.buttonHoverDuration } }

    function identity(s) { return String(s || '').toLowerCase().replace(/\.desktop$/, '') }
    readonly property var senderWindow: {
        var name = identity(record.appName), id = identity(record.desktopEntry)
        if (name === 'exdesktop' || id === 'exdesktop') id = 'io.github.exdesktop'
        return ToplevelManager.toplevels.values.find(function(w) {
            var key = identity(w.appId)
            return key && (key === id || key === name || (name && key.endsWith('.' + name)))
        }) || null
    }
    function openSender() {
        var win = senderWindow, key = record.key
        if (NotificationStore.activateDefault(key)) { UiState.closeNotifications(); return }
        if (!win) return
        NotificationStore.hidePopups(key)
        UiState.closeNotifications()
        win.minimized = false
        win.activate()
    }
    // Справа отдельная полоса для крестика. Клик по ней не переходит к отправителю.
    MouseArea {
        id: bodyMouse
        anchors.fill: parent; anchors.rightMargin: 48
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: root.canOpen ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) NotificationStore.dismiss(root.record.key)
            else if (root.canOpen) root.openSender()
        }
    }
    Rectangle {
        id: badge
        x: 14; y: 15; width: 37; height: 37; radius: 13
        color: Qt.alpha(root.accent, .11)
        Image {
            id: appImage
            anchors.centerIn: parent; width: 23; height: 23
            sourceSize: Qt.size(46,46); fillMode: Image.PreserveAspectFit
            source: {
                var icon = String(root.record.appIcon || '')
                if (!icon) return ''
                if (icon.startsWith('/')) return 'file://' + icon
                if (/^(file|image):\/\//.test(icon)) return icon
                return Quickshell.iconPath(icon, true)
            }
        }
        Text {
            visible: appImage.status !== Image.Ready
            anchors.centerIn: parent; text: root.urgent ? '!' : root.sender.slice(0,1).toUpperCase()
            font.family: Theme.fontFamily; font.pixelSize: 17; font.bold: true; color: root.accent
        }
    }
    Column {
        id: details
        x: 63; y: 12; width: Math.max(1,root.width - x - 51); spacing: 3
        Item {
            width: parent.width; height: 19
            Text {
                anchors.left: parent.left; anchors.right: clock.left; anchors.rightMargin: 9
                anchors.verticalCenter: parent.verticalCenter
                text: root.sender; elide: Text.ElideRight; textFormat: Text.PlainText
                font.family: Theme.fontFamily; font.pixelSize: 12; font.weight: Font.DemiBold; color: root.accent
            }
            Text {
                id: clock
                anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatDateTime(root.sent, root.sent.toDateString() === new Date().toDateString() ? 'HH:mm' : 'dd.MM · HH:mm')
                font.family: Theme.fontFamily; font.pixelSize: 11; color: Theme.fgMuted
            }
        }
        Text {
            width: parent.width; text: root.record.summary || ''; visible: text.length > 0
            textFormat: Text.PlainText; color: Theme.reading; font.family: Theme.fontFamily; font.pixelSize: 15; font.weight: Font.DemiBold
            wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight
        }
        Text {
            width: parent.width; visible: text.length > 0; text: root.record.body || ''
            textFormat: Text.PlainText; color: Qt.alpha(Theme.reading,.9); font.family: Theme.fontFamily; font.pixelSize: 13
            wrapMode: Text.Wrap; maximumLineCount: root.compact ? 3 : 7; elide: Text.ElideRight
        }
        NoticeButton {
            visible: root.record.kind === 'screenshot' && !!root.record.imagePath
            label: 'Редактировать снимок'
            onClicked: if (ImageEditor.openScreenshot(root.record.imagePath, root.record.popupScreenName)) NotificationStore.hidePopups(root.record.key)
        }
    }
    NoticeButton {
        id: dismissButton
        objectName: 'dismiss-notice'
        x: root.width - width - 8; y: 8; width: 38; height: 38
        closeIcon: true; hint: 'Убрать уведомление'
        onClicked: NotificationStore.dismiss(root.record.key)
    }
}
