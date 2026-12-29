import QtQuick

QtObject {
    required property var data
    required property real tintOpacity
    readonly property SystemPalette palette: SystemPalette {}
    readonly property color base: data.base ?? palette.window
    readonly property color ink: data.ink ?? palette.windowText
    readonly property bool dark: data.dark ?? (base.hslLightness < 0.5)
    readonly property color focus: data.focus ?? palette.highlight
    readonly property real disabledOpacity: 0.55
    readonly property color focusEdge: focus.hslLightness > 0.5
        ? (dark ? base : ink) : (dark ? ink : base)
    readonly property color inverse: base
    readonly property color accent: Qt.alpha(Qt.tint(ink, Qt.alpha(base, 0.12)), 0.96)
    readonly property color accentHover: Qt.tint(accent, Qt.alpha(base, 0.08))
    readonly property color glass: Qt.alpha(dark ? Qt.darker(base, 1.45) : base, tintOpacity)
    // At the default 48% backdrop, inset surfaces add the tray's 25% tint.
    readonly property color tile: Qt.alpha(dark ? Qt.tint(base, Qt.alpha(ink, 0.15)) : Qt.lighter(base, 1.04), tintOpacity * 25 / 48)
    readonly property color hover: Qt.tint(tile, Qt.alpha(ink, 0.13))
    readonly property color line: Qt.alpha(ink, dark ? 0.14 : 0.12)
    readonly property color shadow: Qt.alpha(Qt.darker(base, 8), dark ? 0.28 : 0.14)
    readonly property color panelShadow: Qt.alpha(Qt.darker(base, 8), dark ? 0.42 : 0.24)
    readonly property color track: Qt.alpha(ink, 0.24)
    readonly property color secondary: Qt.alpha(ink, 0.84)
    readonly property color danger: Qt.alpha(data.negative ?? ink, 0.44)
    function panelAction(selected: bool, highlighted: bool): color {
        // The panel paints the same blurred background as the system tray.
        if (!selected)
            return Qt.alpha(ink, highlighted ? 0.12 : 0)
        return Qt.alpha(highlighted ? accentHover : accent, 0.88)
    }
    function action(selected: bool, highlighted: bool): color {
        return selected ? (highlighted ? accentHover : accent) : (highlighted ? hover : tile)
    }
}
