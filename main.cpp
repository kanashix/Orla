#include <QQmlExtensionPlugin>
#include <qqml.h>
#include "Controls.h"

#include "Preferences.h"
Q_APPLICATION_STATIC(OrlaTint, sharedTint)
OrlaTint *Preferences::tint() { return sharedTint; }

class Orla4Plugin : public QQmlExtensionPlugin {
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QQmlExtensionInterface_iid)
public:
    void registerTypes(const char *uri) override {
        qmlRegisterType<Preferences>(uri,1,0,"Preferences");
        qmlRegisterType<Controls>(uri,1,0,"DesktopControls");
    }
};
#include "main.moc"
