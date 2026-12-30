pragma ComponentBehavior: Bound
import QtQuick
import QtCore
import org.kde.plasma.private.volume as Volume

Item {
    id: memory
    required property var streams
    required property var outputs
    property alias location: preferences.location

    Settings {
        id: preferences
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/Orla/routes.ini"
    }

    function key(stream) {
        const props = stream?.properties
        const id = props?.["application.id"]
        const name = props?.["application.name"] || stream?.client?.name
        const binary = props?.["application.process.binary"]
        if (id) return "id-" + encodeURIComponent(id)
        if (!name && !binary) return ""
        return "app-" + encodeURIComponent(JSON.stringify([binary || "", name || ""]))
    }

    function remember(stream, name) {
        const app = key(stream)
        if (!app || !name) return
        preferences.setValue(app, name)
        preferences.sync()
    }

    function rememberMute(stream, muted) {
        const app = key(stream)
        if (!app) return
        preferences.setValue("mute/" + app, muted ? "muted" : "audible")
        preferences.sync()
    }

    function validVolume(level) {
        return Number.isInteger(level) && level >= 0 && level <= 1.5 * Volume.PulseAudio.NormalVolume
    }

    function rememberVolume(stream, level) {
        const app = key(stream)
        if (!app || !stream.volumeWritable || !validVolume(level)) return
        preferences.setValue("volumes/" + app, level)
        flush.restart()
    }

    // Keep disk writes off the slider's pointer-move path.
    Timer { id: flush; interval: 250; onTriggered: preferences.sync() }
    Component.onDestruction: if (flush.running) preferences.sync()

    // A stream can start before its saved device appears during login.
    Instantiator {
        id: sinks
        model: memory.outputs
        delegate: QtObject {
            required property var model
            readonly property var sink: model.PulseObject
        }
        onObjectAdded: (index, object) => {
            for (let i = 0; i < clients.count; ++i)
                clients.objectAt(i)?.restore(object.sink)
        }
    }
    Instantiator {
        id: clients
        model: memory.streams
        delegate: Timer {
            required property var model
            readonly property var stream: model.PulseObject
            readonly property string app: memory.key(stream)
            readonly property string volumeKey: stream?.volumeWritable && app ? "volumes/" + app : ""
            function restoreVolume() {
                if (!volumeKey) return
                const level = Number(preferences.value(volumeKey, -1))
                if (!memory.validVolume(level)) return
                if (stream.volume !== level) stream.volume = level
                return true
            }
            function restoreMute() {
                if (!app || !stream) return
                const state = preferences.value("mute/" + app, "")
                if (state !== "muted" && state !== "audible") return
                const muted = state === "muted"
                if (stream.muted !== muted) stream.muted = muted
                return true
            }
            // Some clients publish their initial audio settings after the stream appears.
            interval: 250
            onTriggered: {
                restoreVolume()
                restoreMute()
            }
            onVolumeKeyChanged: {
                if (restoreVolume()) restart()
            }
            function restore(sink) {
                if (!app || !sink?.name || !stream || stream.deviceIndex === sink.index) return
                if (preferences.value(app, "") === sink.name) stream.deviceIndex = sink.index
            }
            onAppChanged: {
                if (restoreMute()) restart()
                for (let i = 0; i < sinks.count; ++i)
                    restore(sinks.objectAt(i)?.sink)
            }
        }
    }
}
