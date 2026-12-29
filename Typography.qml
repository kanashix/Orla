import QtQuick

QtObject {
    required property string family
    required property real points
    readonly property real scale: Math.min(13, Math.max(9, points)) / 10

    function make(px: real, weight: int): font {
        return Qt.font({family: family, pixelSize: Math.round(px * scale),
                        weight: weight, features: {tnum: 1}})
    }

    readonly property font caption: make(13, Font.Normal)
    readonly property font body: make(14, Font.Normal)
    readonly property font panel: make(14, Font.DemiBold)
    readonly property font label: make(15, Font.DemiBold)
    readonly property font tab: make(16, Font.DemiBold)
    readonly property font title: make(20, Font.Bold)
    readonly property font value: make(24, Font.Bold)
    readonly property font display: make(40, Font.Bold)
}
