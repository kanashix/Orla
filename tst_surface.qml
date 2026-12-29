import QtQuick
import QtCore
import QtTest
import "engine4" as Backend

TestCase {
    name: "OrlaSurface"
    Backend.Preferences { id: preferences }
    Appearance { id: companion }
    SurfacePalette {
        id: colors
        tintOpacity: companion.tintOpacity
        data: ({base: "#333333", ink: "#ffffff", dark: true})
    }
    OrlaSurface { id: card; tones: colors; color: colors.tile }
    function test_panelTint() {
        for (const hovered of [false, true]) {
            card.color = colors.panelAction(false, hovered)
            fuzzyCompare(card.color.a, hovered ? 0.12 : 0, 0.001)
            compare(card.outlined, hovered)
            if (!hovered)
                compare(card.shadow.color.a, 0)
            fuzzyCompare(colors.panelAction(true, hovered).a, 0.88, 0.001)
        }
        card.color = Qt.binding(() => colors.tile)
        compare(colors.ink.a, 1)
    }
    function test_edges() {
        const original = colors.data
        try {
            const edge = card.children.find(item => item.border !== undefined)
            verify(edge !== undefined)
            compare(edge.border.width, 1)
            compare(edge.border.color, colors.line)
            const darkShadow = card.shadow.color.a
            const darkLine = edge.border.color.hslLightness
            colors.data = {base: "#eff0f1", ink: "#232629", dark: false}
            verify(card.shadow.color.a > 0 && card.shadow.color.a < darkShadow)
            verify(edge.border.color.hslLightness < darkLine)
            const controlShadow = card.shadow.color.a
            card.panelSurface = true
            verify(card.shadow.color.a > controlShadow)
            card.keyboardFocus = true
            compare(edge.border.width, 2)
            compare(edge.border.color, colors.focus)
        } finally {
            colors.data = original
            card.panelSurface = false
            card.keyboardFocus = false
        }
    }
    function test_theme() {
        const darkLightness = colors.tile.hslLightness
        verify(darkLightness < colors.ink.hslLightness)
        colors.data = {base: "#eff0f1", ink: "#232629", dark: false}
        verify(colors.tile.hslLightness > darkLightness)
        verify(colors.tile.hslLightness > colors.ink.hslLightness)
        verify(colors.accent.hslLightness < colors.inverse.hslLightness)
    }
    function test_sharedOpacity() {
        if (!StandardPaths.writableLocation(StandardPaths.GenericConfigLocation).toString().endsWith("/test/config"))
            skip("Run via CTest with an isolated configuration directory")
        for (const value of [45, 82, 95, 48]) {
            preferences.apply("opacity", 0, value)
            compare(companion.tintOpacity, value / 100)
            fuzzyCompare(colors.glass.a, value / 100, 0.003)
            fuzzyCompare(colors.tile.a, value / 100 * 25 / 48, 0.003)
            verify(colors.hover.a > colors.tile.a)
        }
        fuzzyCompare(colors.tile.a, 0.25, 0.003)
    }
}
