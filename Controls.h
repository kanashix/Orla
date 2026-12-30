#pragma once
#include <KLocalizedString>
#include "DdcTarget.h"

#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusObjectPath>
#include <QDBusPendingCallWatcher>
#include <QDBusVariant>
#include <QProcess>
#include <QRegularExpression>
#include <QSet>
#include <QSettings>
#include <QStandardPaths>
#include <QTimer>
#include <QUrl>
#include <QVariantMap>
#include <functional>
#include <memory>
#include <QGuiApplication>
#include <QFile>
#include <QScreen>
#include <QWindow>
#include <QFont>
#include <QPalette>
#include <QFileSystemWatcher>
#include <QPainterPath>
#include <KWindowEffects>

class Controls : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantMap state READ state NOTIFY changed)

public:
    explicit Controls(QObject *parent = nullptr) : QObject(parent)
    {
        connect(&poll_, &QTimer::timeout, this, &Controls::refresh);
        poll_.setInterval(3000);
        connect(qGuiApp, &QGuiApplication::screenAdded, this, &Controls::resetDisplays);
        connect(qGuiApp, &QGuiApplication::screenRemoved, this, &Controls::resetDisplays);
        session().connect(brightnessService, brightnessPath, brightnessService, "DisplayAdded", this, SLOT(resetDisplays()));
        session().connect(brightnessService, brightnessPath, brightnessService, "DisplayRemoved", this, SLOT(resetDisplays()));
        connect(&themeWatcher_, &QFileSystemWatcher::fileChanged, this, [this]{
            QTimer::singleShot(55,this,&Controls::readTheme);
        });
        readTheme();
    }

    Q_INVOKABLE void systemSettings() {
        if (!QProcess::startDetached("systemsettings",QStringList{}))
            emit error(i18nd("orla", "Could not open System Settings."));
    }

    Q_INVOKABLE QString uptime() const {
        QFile file("/proc/uptime");
        if (!file.open(QIODevice::ReadOnly)) return i18nd("orla", "Desktop");
        int minutes=file.readAll().split(' ').first().toDouble()/60;
        QString up = minutes>=1440 ? i18nd("orla", "Up for %1 d and %2 h", minutes/1440, minutes/60%24)
                   : i18nd("orla", "Up for %1 h and %2 min", minutes/60, minutes%60);
        return up;
    }
    Q_INVOKABLE void blur(QWindow *popup) {
        if (!popup || !popup->isVisible() || popup->objectName()!="OrlaPopup") return;
        const auto inset = popup->property("shadowMargin").toInt();
        const QRectF full = QRectF(0,0,popup->width(),popup->height()).adjusted(inset,inset,-inset,-inset);
        if (full.isEmpty()) return;
        const auto bounds = popup->property("blurBounds");
        const QRectF area = bounds.isValid() ? bounds.toRectF().intersected(full) : full;
        if (area.isEmpty()) return;
        const auto radius = 24 * area.width() / full.width();
        QPainterPath shape;
        shape.addRoundedRect(area,radius,radius);
        KWindowEffects::enableBlurBehind(popup,true,QRegion(shape.toFillPolygon().toPolygon()));
    }
    QVariantMap state() const { return state_; }

    Q_INVOKABLE void setActive(bool active)
    {
        active_ = active;
        if (active_) {
            poll_.start();
            refresh();
        } else {
            poll_.stop();
        }
    }

    Q_INVOKABLE void act(const QString &key, int value = 0)
    {
        value = qBound(0, value, 100);
        if (key == "volume" && state_.value("volume").toInt() >= 0) {
            command(key, "wpctl", {"set-volume", "@DEFAULT_AUDIO_SINK@", QString::number(value) + "%"}, value);
        } else if (key.startsWith("brightness:")) {
            const auto target = targets_.value(key);
            if (!active_ || target.maximum <= 0) return;
            const int raw = qMax(1, qRound(value * target.maximum / 100.0));
            if (!target.path.isEmpty())
                invoke(key, session(), brightnessService, target.path, brightnessInterface, "SetBrightness",
                       {raw, 0u}, value);
            else if (!target.ddc.isEmpty())
                command(key, "ddcutil", target.ddc + QStringList{"setvcp", "10", QString::number(raw)}, value);
        } else if (key == "mute" && state_.value("volume").toInt() >= 0) {
            command(key, "wpctl", {"set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"});
        } else if (key == "mic" && on("micAvailable")) {
            command(key, "wpctl", {"set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle"});
        } else if (key == "micVolume" && on("micAvailable")) {
            command(key, "wpctl", {"set-volume", "@DEFAULT_AUDIO_SOURCE@", QString::number(value) + "%"}, value);
        } else if (key == "dark") {
            toggleDark();
        } else if (key == "night" && on("nightAvailable")) {
            if (!busy_.contains(key)) {
                busy_.insert(key);
                run("kwriteconfig6", {"--file", "kwinrc", "--group", "NightColor",
                                      "--key", "Active", "--type", "bool", on("night") ? "false" : "true"},
                    [this, key](bool ok, const QString &) {
                    if (!ok) return finish(key, false);
                    call(session(), "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure", {},
                         [this, key](const QDBusMessage &reply) { finish(key, succeeded(reply)); });
                });
            }
        } else if (key == "awake") {
            toggleAwake();
        } else if (key == "lock") {
            invoke(key, session(), "org.freedesktop.ScreenSaver", "/ScreenSaver",
                   "org.freedesktop.ScreenSaver", "Lock", {});
        } else if (key == "suspend") {
            constexpr auto service = "org.freedesktop.PowerManagement";
            invoke(key, session(), service, "/org/freedesktop/PowerManagement", service, "Suspend", {});
        } else if (key == "reboot" || key == "shutdown") {
            invoke(key, session(), "org.kde.Shutdown", "/Shutdown", "org.kde.Shutdown",
                   key == "reboot" ? "logoutAndReboot" : "logoutAndShutdown", {});
        } else {
            emit error(i18nd("orla", "This control is unavailable."));
        }
    }

signals:
    void changed();
    void error(const QString &message);

private:
    using Reply = std::function<void(const QDBusMessage &)>;
    using CommandReply = std::function<void(bool, const QString &)>;
    static constexpr auto properties = "org.freedesktop.DBus.Properties";
    static constexpr auto brightnessService = "org.kde.ScreenBrightness";
    static constexpr auto brightnessPath = "/org/kde/ScreenBrightness";
    static constexpr auto brightnessInterface = "org.kde.ScreenBrightness.Display";

    QVariantMap state_{
        {"volume", -1}, {"micVolume", -1}, {"displaysReady", false},
        {"muted", false}, {"micMuted", false}, {"cpu", -1}, {"ram", -1},
        {"micAvailable", false}, {"dark", false}, {"awake", false}, {"night", false},
        {"nightAvailable", false}, {"network", false}, {"ip", QString{}}, {"interface", QString{}}
    };
    QTimer poll_;
    bool active_ = false;
    QSet<QString> busy_;
    QSet<QString> reading_;
    QHash<QString, int> deferred_;
    struct Target {
        QString path;
        QStringList ddc;
        int maximum = 0;
        int current = 0;
    };
    using Targets = QHash<QString, Target>;
    Targets targets_;
    int generation_ = 0;
    bool scanning_ = false;
    qulonglong cpuTotal_ = 0;
    qulonglong cpuIdle_ = 0;
    QVariant inhibitCookie_;

    static QDBusConnection session() { return QDBusConnection::sessionBus(); }
    bool on(const QString &key) const { return state_.value(key).toBool(); }

    void update(const QVariantMap &values)
    {
        bool dirty = false;
        for (auto it = values.constBegin(); it != values.constEnd(); ++it) {
            if (state_.value(it.key()) != it.value()) {
                state_.insert(it.key(), it.value());
                dirty = true;
            }
        }
        if (dirty) emit changed();
    }

    static bool succeeded(const QDBusMessage &reply) { return reply.type() == QDBusMessage::ReplyMessage; }
    static QVariant result(const QDBusMessage &reply) { return reply.arguments().value(0); }

    void call(const QDBusConnection &bus, const QString &service, const QString &path,
              const QString &iface, const QString &method, const QVariantList &args, Reply done)
    {
        auto message = QDBusMessage::createMethodCall(service, path, iface, method);
        message.setArguments(args);
        message.setAutoStartService(false);
        auto *watcher = new QDBusPendingCallWatcher(bus.asyncCall(message, 1800), this);
        connect(watcher, &QDBusPendingCallWatcher::finished, this, [watcher, done] {
            const auto reply = watcher->reply();
            watcher->deleteLater();
            done(reply);
        });
    }

    void run(const QString &program, const QStringList &args, CommandReply done)
    {
        auto *process = new QProcess(this);
        auto environment = QProcessEnvironment::systemEnvironment();
        environment.insert("LC_ALL", "C");
        process->setProcessEnvironment(environment);
        process->setStandardErrorFile(QProcess::nullDevice());
        connect(process, &QProcess::finished, this, [process, done](int code, QProcess::ExitStatus status) {
            const QString output = QString::fromUtf8(process->readAllStandardOutput()).trimmed();
            process->deleteLater();
            done(status == QProcess::NormalExit && code == 0, output);
        });
        connect(process, &QProcess::errorOccurred, this, [process, done](QProcess::ProcessError failure) {
            if (failure != QProcess::FailedToStart) return;
            process->deleteLater();
            done(false, {});
        });
        QTimer::singleShot(2200, process, [process] {
            if (process->state() != QProcess::NotRunning) process->kill();
        });
        process->start(program, args);
    }

    bool startAction(const QString &key, int value)
    {
        if (!busy_.contains(key)) {
            busy_.insert(key);
            return true;
        }
        if (value >= 0) deferred_.insert(key, value);
        return false;
    }

    void finish(const QString &key, bool ok)
    {
        busy_.remove(key);
        if (!ok) emit error(i18nd("orla", "Could not apply this setting."));
        if (deferred_.contains(key)) act(key, deferred_.take(key));
        refresh();
    }

    void command(const QString &key, const QString &program, const QStringList &args, int value = -1)
    {
        if (!startAction(key, value)) return;
        run(program, args, [this, key](bool ok, const QString &) { finish(key, ok); });
    }

    void invoke(const QString &key, const QDBusConnection &bus, const QString &service, const QString &path,
                const QString &iface, const QString &method, const QVariantList &args, int value = -1)
    {
        if (!startAction(key, value)) return;
        call(bus, service, path, iface, method, args,
             [this, key](const QDBusMessage &reply) { finish(key, succeeded(reply)); });
    }

    void toggleAwake()
    {
        const QString key = "awake";
        if (!startAction(key, -1)) return;
        const QString service = "org.freedesktop.PowerManagement.Inhibit";
        const QString path = "/org/freedesktop/PowerManagement/Inhibit";
        // PowerDevil ties this cookie to the connection, including while the window is hidden.
        const bool enable = !inhibitCookie_.isValid();
        call(session(), service, path, service, enable ? "Inhibit" : "UnInhibit",
             enable ? QVariantList{"Orla", i18nd("orla", "Keep the session awake")} : QVariantList{inhibitCookie_},
             [this, key, enable](const QDBusMessage &reply) {
            const bool ok = succeeded(reply) && (!enable || result(reply).isValid());
            if (ok) {
                inhibitCookie_ = enable ? result(reply) : QVariant{};
                update({{key, enable}});
            }
            finish(key, ok);
        });
    }

    QFileSystemWatcher themeWatcher_;
    void readTheme()
    {
        const auto path = QStandardPaths::writableLocation(QStandardPaths::ConfigLocation)+"/kdeglobals";
        if (themeWatcher_.files().isEmpty() && QFile::exists(path)) themeWatcher_.addPath(path);
        QSettings theme(path,QSettings::IniFormat);
        const auto palette = QGuiApplication::palette();
        auto color = [&](const QString &key,QPalette::ColorRole role){
            const auto rgb=theme.value(key).toStringList();
            if (rgb.size()!=3) return palette.color(role);
            QColor result(rgb[0].toInt(),rgb[1].toInt(),rgb[2].toInt());
            return result.isValid()?result:palette.color(role);
        };
        const auto base=color("Colors:Window/BackgroundNormal",QPalette::Window);
        const auto ink=color("Colors:Window/ForegroundNormal",QPalette::WindowText);
        const auto focus=color("Colors:Window/DecorationFocus",QPalette::Highlight);
        const auto negative=color("Colors:Window/ForegroundNegative",QPalette::BrightText);
        // QSettings exposes the INI [General] section as root keys.
        auto font=QGuiApplication::font();
        const auto spec=theme.value("font").toStringList().join(',');
        if (!spec.isEmpty() && !font.fromString(spec)) font=QGuiApplication::font();
        const auto speed=qBound(0.,theme.value("KDE/AnimationDurationFactor",1.).toDouble(),4.);
        update({{"dark",qGray(base.rgb())<128},{"base",base},{"ink",ink},{"focus",focus},
                {"negative",negative},{"family",font.family()},{"pointSize",font.pointSizeF()},{"motion",speed}});
    }

    void toggleDark()
    {
        if (busy_.contains("dark")) return;
        readTheme();
        const auto config = QStandardPaths::writableLocation(QStandardPaths::ConfigLocation);
        const QSettings theme(config + "/kdeglobals", QSettings::IniFormat);
        QSettings saved(config + "/Orla/appearance.ini", QSettings::IniFormat);
        const auto current = theme.value("ColorScheme").toString();
        const bool dark = on("dark");
        if (!current.isEmpty()) saved.setValue(dark ? "dark" : "light", current);
        const QString next = dark ? saved.value("light", "BreezeLight").toString()
                                  : saved.value("dark", "BreezeDark").toString();
        command("dark", "plasma-apply-colorscheme", {next});
    }

    void readAudio(bool input)
    {
        const QString key = input ? "micVolume" : "volume";
        const QString mute = input ? "mic" : "mute";
        if (reading_.contains(key) || busy_.contains(key) || busy_.contains(mute)) return;
        reading_.insert(key);
        run("wpctl", {"get-volume", input ? "@DEFAULT_AUDIO_SOURCE@" : "@DEFAULT_AUDIO_SINK@"},
            [this, key, mute, input](bool ok, const QString &output) {
            reading_.remove(key);
            if (busy_.contains(key) || busy_.contains(mute)) return;
            static const QRegularExpression volume(R"(Volume: (\d+(?:\.\d+)?))");
            const auto match = volume.match(output);
            const bool available = ok && match.hasMatch();
            const bool muted = available && output.contains("[MUTED]");
            const int level = available ? qBound(0, qRound(match.captured(1).toDouble() * 100), 100) : -1;
            if (input) update({{"micAvailable", available}, {"micMuted", muted}, {key, level}});
            else update({{key, level}, {"muted", muted}});
        });
    }

    Q_SLOT void resetDisplays()
    {
        ++generation_;
        scanning_ = false;
        QVariantMap changes{{"displaysReady", false}};
        for (const auto &key : targets_.keys()) {
            deferred_.remove(key);
            changes[key] = -1;
        }
        targets_.clear();
        update(changes);
        if (active_) QTimer::singleShot(100, this, &Controls::readBrightness);
    }

    struct Scan {
        int generation;
        QList<OutputInfo> screens;
        Targets found;
        int pending = 0;
        QStringList ambiguous;
    };
    using ScanPtr = std::shared_ptr<Scan>;

    void publishDisplays(const ScanPtr &scan)
    {
        if (scan->generation != generation_) return;
        scanning_ = false;
        QVariantMap changes{{"displaysReady", true}};
        for (const auto &s : scan->screens) {
            const auto key = "brightness:" + s.port;
            const auto target = scan->found.value(s.port);
            if (busy_.contains(key)) continue;
            if (target.maximum <= 0) {
                targets_.remove(key);
                changes[key] = -1;
            } else {
                targets_[key] = target;
                changes[key] = qBound(0, qRound(100.0 * target.current / target.maximum), 100);
            }
        }
        update(changes);
    }

    void readExternal(const ScanPtr &scan)
    {
        if (scan->generation != generation_) return;
        QStringList missing;
        for (const auto &s : scan->screens)
            if (!s.internal() && !scan->found.contains(s.port) && !busy_.contains("brightness:" + s.port))
                missing << s.port;
        if (missing.isEmpty() || QStandardPaths::findExecutable("ddcutil").isEmpty())
            return publishDisplays(scan);
        run("ddcutil", {"detect", "--brief"}, [this, scan, missing](bool ok, const QString &listing) {
            if (scan->generation != generation_) return;
            if (!ok) return publishDisplays(scan);
            const auto detected = ddcTargets(listing);
            for (const auto &port : missing) {
                const auto args = detected.value(port);
                if (args.isEmpty()) continue;
                ++scan->pending;
                run("ddcutil", args + QStringList{"getvcp", "10", "--terse"},
                    [this, scan, args, port](bool received, const QString &output) {
                    static const QRegularExpression vcp(R"(^VCP 10 C (\d+) (\d+)$)");
                    const auto result = vcp.match(output);
                    if (received && result.hasMatch())
                        scan->found[port] = {{}, args, result.captured(2).toInt(), result.captured(1).toInt()};
                    if (--scan->pending == 0) publishDisplays(scan);
                });
            }
            if (!scan->pending) publishDisplays(scan);
        });
    }

    void readBrightness()
    {
        if (!active_ || scanning_) return;
        scanning_ = true;
        auto scan = std::make_shared<Scan>();
        scan->generation = generation_;
        for (const auto screen : QGuiApplication::screens())
            scan->screens.append({screen->name(), screen->model().trimmed()});
        call(session(), brightnessService, brightnessPath, properties, "Get",
             {brightnessService, "DisplaysDBusNames"}, [this, scan](const QDBusMessage &reply) {
            if (scan->generation != generation_) return;
            const auto names = qdbus_cast<QDBusVariant>(result(reply)).variant().toStringList();
            scan->pending = names.size();
            if (!scan->pending) return readExternal(scan);
            for (const auto &name : names) {
                const QString path = QString(brightnessPath) + '/' + name;
                call(session(), brightnessService, path, properties, "GetAll", {brightnessInterface},
                     [this, scan, path](const QDBusMessage &info) {
                    const auto values = qdbus_cast<QVariantMap>(result(info));
                    const auto port = powerPort(scan->screens, values.value("Label").toString(),
                                                values.value("IsInternal").toBool());
                    if (!port.isEmpty() && values.contains("Brightness") && values.value("MaxBrightness").toInt() > 0) {
                        if (scan->found.contains(port)) scan->ambiguous << port;
                        scan->found[port] = {path, {}, values.value("MaxBrightness").toInt(), values.value("Brightness").toInt()};
                    }
                    if (--scan->pending) return;
                    for (const auto &duplicate : scan->ambiguous) scan->found.remove(duplicate);
                    readExternal(scan);
                });
            }
        });
    }

    void readNetwork()
    {
        const QString key = "network";
        if (reading_.contains(key)) return;
        reading_.insert(key);
        run("nmcli", {"-t", "-e", "no", "-f", "DEVICE,TYPE,STATE", "device"},
            [this, key](bool ok, const QString &output) {
            const auto lines = output.split('\n').filter(QRegularExpression(R"(:(ethernet|wifi|gsm|cdma):connected$)"));
            if (!ok || lines.isEmpty()) {
                reading_.remove(key);
                update({{key, false}, {"networkType", QString{}}, {"interface", QString{}}, {"ip", QString{}}});
                return;
            }
            const auto type = lines.first().section(':', 1, 1);
            const QString device = lines.first().section(':', 0, 0);
            run("nmcli", {"-g", "IP4.ADDRESS", "device", "show", device},
                [this, key, device, type](bool success, const QString &address) {
                reading_.remove(key);
                update({{key, true}, {"networkType", type}, {"interface", device},
                        {"ip", success ? address.section('\n', 0, 0).section('/', 0, 0) : QString{}}});
            });
        });
    }

    void readPerformance()
    {
        QFile cpu("/proc/stat");
        if (cpu.open(QIODevice::ReadOnly)) {
            const auto counters = cpu.readLine().simplified().split(' ');
            if (counters.size() >= 9 && counters.first() == "cpu") {
                qulonglong total = 0;
                for (int i = 1; i <= 8; ++i) total += counters[i].toULongLong();
                const auto idle = counters[4].toULongLong() + counters[5].toULongLong();
                if (cpuTotal_ && total > cpuTotal_ && idle >= cpuIdle_) {
                    const auto usage = 100.0 * (1.0 - double(idle - cpuIdle_) / double(total - cpuTotal_));
                    update({{"cpu", qBound(0, qRound(usage), 100)}});
                }
                cpuTotal_ = total;
                cpuIdle_ = idle;
            }
        }
        QFile ram("/proc/meminfo");
        if (ram.open(QIODevice::ReadOnly)) {
            const QString memory = QString::fromLatin1(ram.readAll());
            static const QRegularExpression total(R"((?:^|\n)MemTotal:\s+(\d+))");
            static const QRegularExpression available(R"((?:^|\n)MemAvailable:\s+(\d+))");
            const double capacity = total.match(memory).captured(1).toDouble();
            const auto free = available.match(memory);
            if (capacity > 0 && free.hasMatch())
                update({{"ram", qBound(0, qRound(100 * (1 - free.captured(1).toDouble() / capacity)), 100)}});
        }
    }

    void readNight()
    {
        const QString key = "night";
        if (reading_.contains(key) || busy_.contains(key)) return;
        reading_.insert(key);
        call(session(), "org.kde.KWin", "/org/kde/KWin/NightLight", properties, "GetAll",
             {"org.kde.KWin.NightLight"}, [this, key](const QDBusMessage &reply) {
            reading_.remove(key);
            if (busy_.contains(key)) return;
            const auto values = qdbus_cast<QVariantMap>(result(reply));
            update({{key, values.value("enabled").toBool()},
                    {"nightAvailable", values.value("available").toBool()}});
        });
    }

    void refresh()
    {
        if (!active_) return;
        readTheme();
        readAudio(false);
        readAudio(true);
        readBrightness();
        readNetwork();
        readNight();
        readPerformance();
    }
};
