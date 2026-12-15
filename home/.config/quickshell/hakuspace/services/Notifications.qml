pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

QtObject {
    id: root

    // Records contain presentation data only. Protocol objects live in _handles
    // while active and are removed synchronously when closed() is delivered.
    // Keep at most 100 records unless live protocol notifications require more.
    readonly property int historyLimit: 100
    property var records: []
    readonly property int count: records.filter(function(record) {
        return !record.transient && !record.dismissed
    }).length
    property var _handles: ({})
    readonly property int limit: PanelOptions.num('noticeCount',3,1,5)
    readonly property bool occupied: PanelOptions.controlOpen || PanelOptions.runningOpen || !!UiState.activePanel || LockState.locked
    onOccupiedChanged: if (occupied && _started) hidePopups()
    onLimitChanged: if (_started) trimPopups()
    property var _paused: ({})
    function trimPopups() {
        let count = {}, changed = false
        let updated = records.slice()
        for (let i=updated.length-1;i>=0;--i) {
            let item=updated[i]
            if (!item.popupEligible || item.dismissed || !item.live) continue
            let name=item.popupScreenName
            count[name]=(count[name]||0)+1
            if (count[name]>limit) {
                updated[i]=Object.assign({},item,{popupEligible:false}); changed=true
            }
        }
        if (changed) records=updated
    }
    function hover(key, inside) {
        if (inside && _deadlines[key]) {
            _paused[key]=Math.max(1,_deadlines[key]-Date.now()); delete _deadlines[key]
        } else if (!inside && _paused[key]) {
            if (_handles[key]) _deadlines[key]=Date.now()+_paused[key]
            delete _paused[key]
        }
        arm()
    }
    function arm() {
        expiryTimer.stop()
        let next=Infinity
        for (let k in _deadlines) next=Math.min(next,_deadlines[k])
        if (isFinite(next)) {expiryTimer.interval=Math.min(2147483647,Math.max(1,next-Date.now())); expiryTimer.start()}
    }
    property var _deadlines: ({})
    property var _bellItems: ({})
    property int _nextKey: 1
    property var _memory: null
    property bool _started: false
    property bool dnd: false

    // Track live notification bell controls per screen and status edge.
    function setBellItem(screenName, edge, item) {
        if (!screenName || !edge) return
        var key = screenName + ":" + edge
        if ((_bellItems[key] || null) === (item || null)) return
        var next = Object.assign({}, _bellItems)
        if (item) next[key] = item
        else delete next[key]
        _bellItems = next
    }

    function bellItemForScreen(screenName, edge) {
        return _bellItems[(screenName || "") + ":" + (edge || ChromeLayout.statusEdge)] || null
    }

    function anchorRectForScreen(screen) {
        if (!screen) return {x: 0, y: 0, width: 0, height: 0}
        var item = bellItemForScreen(screen.name, ChromeLayout.statusEdge)
        if (item && item.visible && item.width > 0 && item.height > 0) {
            var rect = ScreenGeometry.itemRect(item)
            if (isFinite(rect.x) && isFinite(rect.y)) return rect
        }
        return ScreenGeometry.barAnchor(screen.height, screen.width - Theme.pad - Theme.fontSize * 2, Theme.fontSize * 2)
    }

    onDndChanged: {
        if (dnd) hidePopups()
    }

    // Toggles do-not-disturb mode and hides active popups if enabled.
    function toggleDnd() { dnd = !dnd }

    // Hide one popup or all popups while preserving their history entries.
    function hidePopups(key) {
        records = records.map(function(record) {
            return record.popupEligible && (key === undefined || record.key === key)
                ? Object.assign({}, record, { popupEligible: false }) : record
        })
    }

    // Resolves primary screen name used as the popup destination fallback.
    function popupScreen() {
        return Quickshell.screens.length ? Quickshell.screens[0].name : ""
    }

    // Filters and returns the latest visible popup records for a screen.
    function popupForScreen(screenName) {
        var target = popupScreen()
        return records.filter(function(record) {
            var originAvailable = false
            for (var i = 0; i < Quickshell.screens.length; ++i)
                if (Quickshell.screens[i].name === record.popupScreenName) originAvailable = true
            return record.live && record.popupEligible && !record.dismissed && !dnd
                && !root.occupied
                && (record.popupScreenName === screenName
                    || (!originAvailable && screenName === target))
        }).slice(-limit).reverse()
    }

    onRecordsChanged: {
        if (_memory) _memory.recordsJson = JSON.stringify(records)
    }

    // Evict oldest closed records while preserving every live protocol handle.
    function boundedRecords(items) {
        var excess = Math.max(0, items.length - historyLimit)
        return items.filter(function(record) {
            if (excess > 0 && !record.live) {
                --excess
                return false
            }
            return true
        })
    }

    // Initializes notification store with persisted records from memory.
    function start(memory) {
        // The reloadable holder belongs to ShellRoot, where Quickshell can
        // match it to the preceding configuration generation.
        _memory = memory
        // Архив из другой сессии может содержать повторные номера и устаревший счётчик.
        // Номера нужны только интерфейсу. Не меняем протокольные id приложений.
        var saved = JSON.parse(memory.recordsJson || "[]")
        var next = Math.max(1, Number(memory.nextKey) || 1)
        for (var item of saved) {
            if (Number.isSafeInteger(item.key)) next = Math.max(next, item.key + 1)
        }
        var seen = new Set()
        var restored = saved.map(function(record) {
            var key = record.key
            if (!Number.isSafeInteger(key) || key < 1 || seen.has(key)) key = next++
            seen.add(key)
            return Object.assign({}, record, { key: key, popupEligible: false })
        })
        _nextKey = next
        memory.nextKey = next
        records = boundedRecords(restored)
        _started = true
        return server
    }

    // Finds array index of a notification by its tracking key.
    function indexOfKey(key) {
        for (var i = 0; i < records.length; ++i) {
            if (records[i].key === key) return i
        }
        return -1
    }

    // Finds active notification key corresponding to a notification ID.
    function activeKeyForId(id, allowUnbound) {
        for (var i = 0; i < records.length; ++i) {
            var record = records[i]
            if (record.id === id && record.live && (_handles[record.key] || allowUnbound))
                return record.key
        }
        return null
    }

    // Creates an immutable record snapshot from an incoming notification object.
    function snapshot(notification, previous, key) {
        var actions = []
        for (var i = 0; i < notification.actions.length; ++i) {
            var action = notification.actions[i]
            actions.push({ identifier: action.identifier, text: action.text })
        }
        // Preserve only bounded local screenshot metadata, never infer it from body text.
        var hints = notification.hints || {}
        var imagePath = hints["x-hakuspace-path"]
        var screenshot = hints["x-hakuspace-kind"] === "screenshot"
            && typeof imagePath === "string" && imagePath.length <= 4096
            && imagePath[0] === "/" && !/[\u0000-\u001f]/.test(imagePath)
            && imagePath.toLowerCase().endsWith(".png")
        return {
            kind: screenshot ? "screenshot" : "",
            imagePath: screenshot ? imagePath : "",
            key: key,
            id: notification.id,
            appName: notification.appName,
            desktopEntry: notification.desktopEntry,
            appIcon: notification.appIcon,
            summary: notification.summary,
            body: notification.body,
            image: notification.image,
            urgency: notification.urgency,
            timestamp: previous ? previous.timestamp : Date.now(),
            expireTimeout: notification.expireTimeout,
            resident: notification.resident,
            transient: notification.transient,
            actions: actions,
            live: true,
            popupEligible: !notification.lastGeneration && !dnd
                           && !root.occupied
                           && (previous ? previous.popupEligible : true),
            popupScreenName: previous ? previous.popupScreenName : popupScreen(),
            read: previous ? previous.read : false,
            dismissed: previous ? previous.dismissed : false,
            expired: false,
            closeReason: ""
        }
    }

    // Refreshes the snapshot for an already tracked notification.
    function refresh(key, notification) {
        if (_handles[key] !== notification) return
        var index = indexOfKey(key)
        if (index < 0) return
        var updated = records.slice()
        updated[index] = snapshot(notification, updated[index], key)
        records = boundedRecords(updated)
    }

    // Computes and registers the timeout deadline for notification expiry.
    function scheduleExpiry(key, notification) {
        let critical = notification.urgency === NotificationUrgency.Critical
        let timeoutMs = critical ? (notification.expireTimeout < 0 ? 10000 : notification.expireTimeout)
                                 : PanelOptions.num('noticeTime',5000,1000,30000)
        if (!timeoutMs) { delete _deadlines[key]; delete _paused[key] }
        else if (_paused[key]) _paused[key] = timeoutMs
        else _deadlines[key] = Date.now() + timeoutMs
        arm()
    }

    // Closes a notification, cleans up handles/deadlines, and updates status.
    function close(key, notification, reason) {
        if (_handles[key] !== notification) return
        delete _handles[key]
        delete _deadlines[key]
        delete _paused[key]
        arm()
        var index = indexOfKey(key)
        if (index < 0) return
        var updated = records.slice()
        var record = updated[index]
        if (record.transient) {
            updated.splice(index, 1)
        } else {
            // No reference to notification or its actions survives closed().
            updated[index] = Object.assign({}, record, {
                live: false,
                popupEligible: false,
                expired: reason === NotificationCloseReason.Expired,
                closeReason: NotificationCloseReason.toString(reason)
            })
        }
        records = boundedRecords(updated)
    }

    // Ingests incoming notification, tracks handle, and sets up signal listeners.
    function accept(notification) {
        if (!_started) throw new Error("Notification arrived before history restore")
        // Quickshell drops an untracked notification after the signal handler.
        notification.tracked = true
        var key = activeKeyForId(notification.id, notification.lastGeneration)
        if (key === null) {
            key = _nextKey++
            if (_memory) _memory.nextKey = _nextKey
            var updated = records.slice()
            updated.push(snapshot(notification, null, key))
            records = boundedRecords(updated)
            trimPopups()
        } else if (_handles[key] !== notification) {
            // Replacement may supply another protocol object with the same id.
            _handles[key] = notification
            refresh(key, notification)
        } else {
            refresh(key, notification)
            scheduleExpiry(key, notification)
            return
        }

        _handles[key] = notification
        scheduleExpiry(key, notification)
        notification.closed.connect(function(reason) { root.close(key, notification, reason) })
        notification.appNameChanged.connect(function() { root.refresh(key, notification) })
        notification.appIconChanged.connect(function() { root.refresh(key, notification) })
        notification.desktopEntryChanged.connect(function() { root.refresh(key, notification) })
        notification.summaryChanged.connect(function() { root.refresh(key, notification) })
        notification.bodyChanged.connect(function() { root.refresh(key, notification) })
        notification.imageChanged.connect(function() { root.refresh(key, notification) })
        notification.urgencyChanged.connect(function() {
            root.refresh(key, notification)
            if (root._handles[key] === notification) root.scheduleExpiry(key, notification)
        })
        notification.expireTimeoutChanged.connect(function() {
            root.refresh(key, notification)
            if (root._handles[key] === notification) root.scheduleExpiry(key, notification)
        })
        notification.residentChanged.connect(function() { root.refresh(key, notification) })
        notification.transientChanged.connect(function() { root.refresh(key, notification) })
        notification.actionsChanged.connect(function() { root.refresh(key, notification) })
        if (notification.hintsChanged) notification.hintsChanged.connect(function() { root.refresh(key, notification) })
    }

    // Dismisses notification by key, hiding it from popups and signaling client.
    function activateDefault(key) {
        var note = _handles[key]
        if (!note) return false
        for (var action of note.actions) {
            if (action.identifier !== "default") continue
            action.invoke()
            if (_handles[key] && !note.resident) dismiss(key)
            return true
        }
        return false
    }

    function dismiss(key) {
        var index = indexOfKey(key)
        if (index < 0) return
        var updated = records.slice()
        updated[index] = Object.assign({}, updated[index], { dismissed: true, popupEligible: false })
        records = boundedRecords(updated)
        var notification = _handles[key]
        if (notification) notification.dismiss()
    }

    // Tells the notification handle to trigger expiration.
    function expire(key) {
        var notification = _handles[key]
        if (notification) notification.expire()
    }

    // Clears all stored records and dismisses active handles.
    function clearAll() {
        if (records.length === 0) return
        records = []
        var keys = Object.keys(_handles)
        for (var i = 0; i < keys.length; ++i) _handles[keys[i]].dismiss()
    }

    // Periodic timer that expires notifications past their deadline.
    // Hover does not pause the notification expiry deadline.
    property Timer expiryTimer: Timer {
        repeat: false
        running: false
        onTriggered: {
            var keys = Object.keys(root._deadlines)
            var now = Date.now()
            for (var i = 0; i < keys.length; ++i) {
                var key = keys[i]
                if (root._deadlines[key] > now) continue
                delete root._deadlines[key]
                let handle = root._handles[key]
                if (handle && (handle.resident || handle.expireTimeout === 0)) root.hidePopups(Number(key))
                else root.expire(Number(key))
            }
            root.arm()
        }
    }

    property Instantiator server: Instantiator {
        active: root._started
        model: 1
        delegate: NotificationServer {
            keepOnReload: true
            persistenceSupported: false
            bodySupported: true
            bodyMarkupSupported: false
            bodyHyperlinksSupported: false
            bodyImagesSupported: false
            actionsSupported: true
            actionIconsSupported: false
            imageSupported: false
            inlineReplySupported: false
            onNotification: notification => root.accept(notification)
        }
    }
}
