import QtQuick
import "engine4" as Backend

Item {
    // Only observe the palette. Hardware polling stays off in companion widgets.
    Backend.DesktopControls { id: source }
    readonly property var theme: source.state
    Backend.Preferences { id: prefs }
    readonly property real tintOpacity: prefs.data.opacity / 100
    function sync() { prefs.syncTint() }
    function blur(window) { source.blur(window) }
}
