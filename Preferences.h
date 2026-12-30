#pragma once
#include <KLocalizedString>
#include <QtDBus>
#include <QSettings>
#include <QApplicationStatic>

// Plasma gives each applet its own QML engine. Share the setting across engines.
class OrlaTint : public QObject {
    Q_OBJECT
    QSettings settings{QStandardPaths::writableLocation(QStandardPaths::ConfigLocation)+"/Orla/widget.ini",QSettings::IniFormat};
public:
    int read() const { return qBound(45,settings.value("opacity",48).toInt(),95); }
    void write(int value) {
        const int opacity=qBound(45,value,95);
        settings.setValue("opacity",opacity);
        emit updated(opacity);
    }
    void refresh() {
        settings.sync();
        emit updated(read());
    }
signals:
    void updated(int opacity);
};

class Preferences : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantMap data READ data NOTIFY changed)
    QVariantMap values;
    QString page;
    int generation = 0;
    bool pending = false;
    const QString input = "/org/kde/KWin/InputDevice";
    const QString desktops = "/VirtualDesktopManager";
    const QString manager = "org.kde.KWin.VirtualDesktopManager";
    const QString props = "org.freedesktop.DBus.Properties";
    static OrlaTint *tint();

    void put(const QString &key,const QVariant &value) {
        if (values.value(key)==value) return;
        values[key]=value;
        emit changed();
    }
    using Callback=std::function<void(QVariant)>;
    void call(QString service,QString path,QString iface,QString method,QVariantList args,Callback done,bool write=false) {
        if (write && pending) return;
        if (write) { pending=true; put("pending",true); }
        auto msg=QDBusMessage::createMethodCall(service,path,iface,method);
        msg.setArguments(args);
        auto *watcher=new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(msg,1800),this);
        connect(watcher,&QDBusPendingCallWatcher::finished,this,[this,watcher,done,write,version=generation]{
            watcher->deleteLater();
            if (write) { pending=false; put("pending",false); }
            if (version!=generation && !write) return;
            if (watcher->isError()) {
                emit error(i18nd("orla", "KDE did not respond to this option."));
                return;
            }
            auto arg=watcher->reply().arguments().value(0);
            if (arg.metaType()==QMetaType::fromType<QDBusVariant>()) arg=arg.value<QDBusVariant>().variant();
            done(arg);
        });
    }
    void pointers() {
        call("org.kde.KWin",input,"org.kde.KWin.InputDeviceManager","ListPointers",{},[this](QVariant reply){
            auto ids=reply.toStringList();
            if (ids.isEmpty()) put("mice",QVariantList{});
            auto items=std::make_shared<QVariantMap>();
            auto remaining=std::make_shared<int>(ids.size());
            for (const auto &id:ids) {
                call("org.kde.KWin",input+"/"+id,props,"GetAll",{"org.kde.KWin.InputDevice"},[this,items,remaining,id](QVariant result){
                    auto d=qdbus_cast<QVariantMap>(result);
                    if (d["supportsPointerAcceleration"].toBool())
                        items->insert(id,QVariantMap{{"name",d["name"]},{"id",id},{"speed",qRound(50*(d["pointerAcceleration"].toDouble()+1))},{"natural",d["naturalScroll"]}});
                    if (--*remaining==0) put("mice",items->values());
                });
            }
        });
    }
    void list(bool keyboard) {
        call(keyboard?"org.kde.keyboard":"org.kde.KWin",keyboard?"/Layouts":desktops,
             keyboard?"org.kde.KeyboardLayouts":props,keyboard?"getLayoutsList":"Get",
             keyboard?QVariantList{}:QVariantList{manager,"desktops"},[this,keyboard](QVariant reply){
            auto array=reply.value<QDBusArgument>();
            if (array.currentSignature()!=(keyboard?"a(sss)":"a(uss)")) { emit error(i18nd("orla", "List unavailable.")); return; }
            const auto &reader=array;
            reader.beginArray();
            QVariantList rows;
            while(!reader.atEnd()) {
                QString id,name,unused;
                uint index=0;
                reader.beginStructure();
                if (keyboard) reader>>id>>unused>>name;
                else reader>>index>>id>>name;
                reader.endStructure();
                rows.append(QVariantMap{{"id",id},{"name",name.isEmpty()?id:name}});
            }
            reader.endArray();
            put(keyboard?"layouts":"desktops",rows);
        });
    }
public:
    Preferences() {
        values["opacity"]=tint()->read();
        connect(tint(),&OrlaTint::updated,this,[this](int opacity){put("opacity",opacity);});
    }
    Q_INVOKABLE void syncTint() { tint()->refresh(); }
    QVariantMap data() const {return values;}
    Q_INVOKABLE void load(QString name) {
        page=name;
        ++generation;
        if (name=="mouse") pointers();
        if (name=="keyboard") {
            list(true);
            call("org.kde.keyboard","/Layouts","org.kde.KeyboardLayouts","getLayout",{},[this](QVariant v){put("layout",v);});
        }
        if (name=="desktops") {
            list(false);
            call("org.kde.KWin",desktops,props,"Get",{manager,"current"},[this](QVariant v){put("current",v);});
        }
        if (name=="notifications")
            call("org.freedesktop.Notifications","/org/freedesktop/Notifications",props,"Get",{"org.freedesktop.Notifications","Inhibited"},[this](QVariant v){put("quiet",v);});
    }
    Q_INVOKABLE void apply(QString key,int index=0,int value=0) {
        auto refresh=[this](QVariant result){
            if(result.metaType().id()==QMetaType::Bool && !result.toBool()) emit error(i18nd("orla", "KDE rejected the change."));
            QTimer::singleShot(160,this,[this]{load(page);});
        };
        if(key=="opacity") {
            tint()->write(value);
        } else if (key=="quiet")
            call("org.kde.kglobalaccel","/component/plasmashell","org.kde.kglobalaccel.Component","invokeShortcut",{"toggle do not disturb"},refresh,true);
        else if (key=="layout" && index>=0 && index<values["layouts"].toList().size())
            call("org.kde.keyboard","/Layouts","org.kde.KeyboardLayouts","setLayout",{uint(index)},refresh,true);
        else if (key=="create" && values.contains("desktops") && values["desktops"].toList().size()<20)
            call("org.kde.KWin",desktops,manager,"createDesktop",{uint(values["desktops"].toList().size()),QString{}},refresh,true);
        else if (key=="desktop") {
            auto id=values["desktops"].toList().value(index).toMap()["id"].toString();
            if(!id.isEmpty()) call("org.kde.KWin",desktops,props,"Set",{manager,"current",QVariant::fromValue(QDBusVariant(id))},refresh,true);
        } else if (key=="speed" || key=="natural") {
            auto mouse=values["mice"].toList().value(index).toMap();
            if (mouse.isEmpty()) return;
            QVariant setting=key=="speed"?QVariant(qBound(0,value,100)/50.0-1.0):QVariant(!mouse["natural"].toBool());
            call("org.kde.KWin",input+"/"+mouse["id"].toString(),props,"Set",
                 {"org.kde.KWin.InputDevice",key=="speed"?"pointerAcceleration":"naturalScroll",QVariant::fromValue(QDBusVariant(setting))},refresh,true);
        }
    }
signals:
    void changed();
    void error(QString message);
};
