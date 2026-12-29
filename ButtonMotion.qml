import QtQuick
import QtQuick.Templates as T

QtObject {
    id: root
    property T.AbstractButton control
    required property int duration
    property Item surface: control ? control.background : null
    property Item label: control ? control.contentItem : null
    property bool hovered: !!control && control.enabled && control.hovered
    property bool down: !!control && control.enabled && control.down

    // Limit edge travel on wide rows. Only the visuals move, never the hit area.
    readonly property real extent: Math.max(1, surface?.width ?? 0, surface?.height ?? 0,
                                            label?.width ?? 0, label?.height ?? 0)
    property real zoom: duration <= 0 ? 1 : down ? 1 - Math.min(0.04, 4 / extent)
                                                : hovered ? 1 + Math.min(0.018, 2 / extent) : 1
    Behavior on zoom {
        enabled: root.duration > 0
        NumberAnimation { duration: root.down ? Math.round(root.duration * 0.65) : root.duration; easing.type: Easing.OutCubic }
    }
    property Binding surfaceScale: Binding { target: root.surface; property: "scale"; value: root.zoom; when: !!root.surface }
    property Binding labelScale: Binding { target: root.label; property: "scale"; value: root.zoom; when: !!root.label }
}
