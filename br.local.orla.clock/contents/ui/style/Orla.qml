pragma Singleton
import QtQuick
import QtCore
import org.kde.kirigami as Kirigami

SurfacePalette {
    id: style
    readonly property int panelRadius: 24
    readonly property int cornerRadius: 16
    readonly property int lineGap: 4
    readonly property int gap: 8
    readonly property int inset: 16
    readonly property int tabSize: 48
    function tabWidth(available, count, expansion) {
        return tabSize + expansion * (available - (count-1)*gap - count*tabSize)
    }
    readonly property Loader bridge: Loader {
        source: StandardPaths.locate(StandardPaths.GenericDataLocation,"plasma/plasmoids/local.orla.panel/contents/ui/Appearance.qml")
    }
    readonly property var appearance: bridge.item
    data: appearance?.theme ?? ({})
    tintOpacity: appearance?.tintOpacity ?? 0.48
    readonly property Typography fonts: Typography {
        family: style.data.family || Kirigami.Theme.defaultFont.family
        points: style.data.pointSize || Kirigami.Theme.defaultFont.pointSize
    }
    readonly property int duration: Math.round(200 * Math.sqrt(Math.max(0, Math.min(4, motion))))
    readonly property real motion: data.motion ?? (Kirigami.Units.longDuration/200)
    readonly property int quick: Math.round(duration*0.6)
    readonly property int panelHeight: 36
    readonly property int panelPadding: 16
    readonly property int panelGap: 8
    function panelWidth(content) { return Math.ceil(content) + 2*panelPadding }
    function sync() { appearance?.sync() }
    function blur(window) { appearance?.blur(window) }
}
