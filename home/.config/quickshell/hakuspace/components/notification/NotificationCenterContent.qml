import QtQuick
import QtQuick.Controls as Controls
import Quickshell
import "../../services"

Item {
    id: root
    signal keyboardInteraction()
    property real maxHeight: 650
    property real maxWidth: 432
    readonly property var entries: NotificationStore.records.filter(r => !r.transient && !r.dismissed).reverse()
    implicitWidth: Math.min(Math.max(444,PanelOptions.num('noticeWidth',390,320,500)),maxWidth)
    implicitHeight: Math.min(maxHeight, entries.length ? Math.max(210, 74 + list.contentHeight) : 222)
    Item {
        id: header
        width: parent.width; height: 52
        Text {
            id: title
            anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
            text: 'Уведомления'; font.family: Theme.fontFamily; font.pixelSize: 18; font.weight: Font.DemiBold; color: Theme.reading
        }
        Rectangle {
            anchors.left: title.right; anchors.leftMargin: 9; anchors.verticalCenter: parent.verticalCenter
            width: Math.max(24, number.implicitWidth+12); height: 23; radius: 11; color: Qt.alpha(Theme.accent, .14)
            visible: title.width + width + actions.width + 28 < root.width
            Text { id: number; anchors.centerIn: parent; text: root.entries.length; font.family: Theme.fontFamily; font.pixelSize: 12; color: Theme.accent }
        }
        Row {
            id: actions; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 7
            NoticeButton {
                id: dndButton
                label: NotificationStore.dnd ? 'Тихий: вкл' : 'Тихий: выкл'; hint: 'Не беспокоить'; selected: NotificationStore.dnd
                onClicked: NotificationStore.toggleDnd()
            }
            NoticeButton {
                id: clearButton
                label: 'Очистить'; enabled: root.entries.length > 0
                onClicked: NotificationStore.clearAll()
            }
            NoticeButton { id: closeButton; closeIcon: true; hint: 'Закрыть центр'; onClicked: UiState.closeNotifications() }
        }
    }
    ListView {
        id: list
        anchors.fill: parent; anchors.topMargin: 62; clip: true; spacing: 8
        boundsBehavior: Flickable.StopAtBounds; currentIndex: -1
        model: ScriptModel { values: root.entries; objectProp: 'key'; comparisonMode: ObjectComparison.Structure }
        remove: Transition { NumberAnimation { property:'opacity'; to:0; duration:PanelOptions.toast } }
        displaced: Transition { NumberAnimation { property:'y'; duration:PanelOptions.toast; easing.type:Easing.OutCubic } }
        delegate: NotificationCard {
            required property var modelData
            record: modelData; width: list.width - (list.contentHeight > list.height ? 8 : 0)
        }
        Controls.ScrollBar.vertical: Controls.ScrollBar {
            policy: Controls.ScrollBar.AsNeeded; width: 4; padding: 0
            contentItem: Rectangle { implicitWidth: 3; color: Qt.alpha(Theme.accent, .6); radius: 2 }
        }
    }
    Column {
        anchors.centerIn: list; visible: !root.entries.length; spacing: 9
        Text { anchors.horizontalCenter: parent.horizontalCenter; font.family: Theme.fontFamily; font.pixelSize: 26; color: Theme.accent; text: '' }
        Text { text: 'Уведомлений пока нет'; font.family: Theme.fontFamily; font.pixelSize: 14; color: Qt.alpha(Theme.reading,.9) }
    }
}
