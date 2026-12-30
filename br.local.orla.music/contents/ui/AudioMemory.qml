pragma ComponentBehavior: Bound
import QtQuick
import QtCore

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
        delegate: QtObject {
            required property var model
            readonly property var stream: model.PulseObject
            readonly property string app: memory.key(stream)
            function restore(sink) {
                if (!app || !sink?.name || !stream || stream.deviceIndex === sink.index) return
                if (preferences.value(app, "") === sink.name) stream.deviceIndex = sink.index
            }
            onAppChanged: {
                for (let i = 0; i < sinks.count; ++i)
                    restore(sinks.objectAt(i)?.sink)
            }
        }
    }
}
