pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root
    property bool isRecording: false
    property string recordTime: ""

    property bool _pidPresent: false
    property string _rawTime: ""

    function _sync() {
        root.isRecording = root._pidPresent
        root.recordTime = root._pidPresent ? root._rawTime : ""
    }

    // record_ctl.sh creates $XDG_RUNTIME_DIR/recording_pid, updates $XDG_RUNTIME_DIR/recording_time every second, and removes both on stop.
    property FileView pidFile: FileView {
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/recording_pid"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onTextChanged: {
            root._pidPresent = text().trim().length > 0
            root._sync()
        }
        onLoadFailed: {
            root._pidPresent = false
            root._sync()
        }
    }

    property FileView timeFile: FileView {
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/recording_time"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onTextChanged: {
            var value = text().trim()
            if (value.length > 0 || !root._pidPresent) {
                root._rawTime = value
                root._sync()
            }
        }
        onLoadFailed: {
            root._rawTime = ""
            root._sync()
        }
    }
}
