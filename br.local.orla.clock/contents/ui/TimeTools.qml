import QtQuick

Item {
    id: tools
    required property var settings
    property int page: 0
    property bool viewing: false
    property double now: Date.now()
    property list<double> laps
    readonly property bool armed: settings.alarmAt > 0
    readonly property bool counting: settings.timerEnd > 0
    readonly property bool paused: settings.timerLeft > 0
    readonly property bool timing: settings.watchStart > 0
    readonly property double elapsed: elapsedAt(now)
    readonly property int remaining: counting ? Math.max(0, Math.ceil((settings.timerEnd-now)/1000))
                                              : paused ? Math.ceil(settings.timerLeft/1000) : settings.timerSeconds
    signal alarmDue(string time)
    signal timerDue()

    function pad(n) { return String(n).padStart(2, "0") }
    function duration(ms, fractions) {
        const s = Math.floor(ms/1000)
        return pad(Math.floor(s/3600))+":"+pad(Math.floor(s/60)%60)+":"+pad(s%60)
             + (fractions ? "."+pad(Math.floor(ms/10)%100) : "")
    }
    function nextAlarm(stamp) {
        const d = new Date(stamp)
        d.setHours(Math.floor(settings.alarmMinutes/60), settings.alarmMinutes%60, 0, 0)
        if (d.getTime() <= stamp) d.setDate(d.getDate()+1)
        return d.getTime()
    }
    function arm() { settings.alarmAt = armed ? 0 : nextAlarm(Date.now()) }
    function tick(stamp) {
        now = stamp
        if (armed && settings.alarmAt <= stamp) {
            const time = new Date(settings.alarmAt).toLocaleTimeString(Qt.locale(), Locale.ShortFormat)
            settings.alarmAt = settings.daily ? nextAlarm(stamp) : 0
            alarmDue(time)
        }
        if (counting && settings.timerEnd <= stamp) {
            resetTimer()
            timerDue()
        }
    }
    function toggleTimer() {
        const stamp = Date.now()
        const wasCounting = counting
        tick(stamp)
        if (wasCounting) {
            if (!counting) return
            settings.timerLeft = settings.timerEnd - stamp
            settings.timerEnd = 0
        } else if (paused || settings.timerSeconds > 0) {
            settings.timerEnd = stamp + (settings.timerLeft || settings.timerSeconds*1000)
            settings.timerLeft = 0
        }
    }
    function resetTimer() {
        settings.timerEnd = 0
        settings.timerLeft = 0
    }
    function elapsedAt(stamp) {
        return settings.watchSaved + (timing ? Math.max(0,stamp-settings.watchStart) : 0)
    }
    function toggleWatch() {
        now = Date.now()
        if (timing) {
            const total = elapsedAt(now)
            settings.watchStart = 0
            settings.watchSaved = total
        } else settings.watchStart = now
    }
    function split() {
        if (timing) laps.unshift(elapsedAt(Date.now()))
        else {
            settings.watchSaved = 0
            laps = []
        }
    }
    onViewingChanged: if (viewing) now = Date.now()
    onPageChanged: now = Date.now()
    Timer {
        interval: tools.viewing && tools.page === 2 && tools.timing ? 33 : tools.counting ? 250 : 1000
        repeat: true
        running: tools.armed || tools.counting || (tools.viewing && tools.page === 2 && tools.timing)
        onTriggered: tools.tick(Date.now())
    }
}
