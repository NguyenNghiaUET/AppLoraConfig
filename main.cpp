#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QDebug>

#include <QDir>
#include <QFileInfoList>

class ConfigManager : public QObject {
    Q_OBJECT
public:
    Q_INVOKABLE QVariantMap loadConfig(const QString &fileName) {
        QFile file(fileName);   // ở đây bạn đã truyền path đầy đủ
        if (!file.open(QIODevice::ReadOnly)) {
            qDebug() << "Cannot open file:" << fileName;
            return {};
        }
        QByteArray data = file.readAll();
        file.close();

        QJsonParseError err;
        QJsonDocument doc = QJsonDocument::fromJson(data, &err);
        if (err.error != QJsonParseError::NoError) {
            qDebug() << "JSON parse error in" << fileName << ":" << err.errorString();
            return {};
        }
        if (!doc.isObject()) {
            qDebug() << "Invalid JSON root in" << fileName;
            return {};
        }
        return doc.object().toVariantMap();
    }

    Q_INVOKABLE bool saveConfig(const QString &fullPath, const QVariantMap &cfg) {
        QFile file(fullPath);
        if (!file.open(QIODevice::WriteOnly)) return false;
        QJsonDocument doc = QJsonDocument::fromVariant(cfg);
        file.write(doc.toJson());
        file.close();
        return true;
    }


    Q_INVOKABLE bool saveConfigAuto(const QString &fileName, const QVariantMap &cfg) {
        QString path = findConfigFile(fileName);   // 👈 thử tìm xem có file cũ
        if (path.isEmpty()) {
            // nếu chưa có thì mặc định lưu vào C:/
            path = "C:/" + fileName;
        }
        QFile file(path);
        if (!file.open(QIODevice::WriteOnly)) return false;
        QJsonDocument doc = QJsonDocument::fromVariant(cfg);
        file.write(doc.toJson());
        file.close();
        return true;
    }
    Q_INVOKABLE QStringList listDrives() {
        QStringList drivesList;
        QFileInfoList drives = QDir::drives();
        for (const QFileInfo &drive : drives) {
            drivesList << drive.absoluteFilePath(); // Ví dụ: "C:/", "D:/", "E:/"
        }
        return drivesList;
    }
private:
    QString findConfigFile(const QString &fileName) {
        QFileInfoList drives = QDir::drives();
        for (const QFileInfo &drive : drives) {
            QString path = drive.absoluteFilePath() + fileName;
            if (QFile::exists(path)) {
                qDebug() << "Found config at:" << path;
                return path;
            }
        }
        return QString();
    }
};


int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    ConfigManager cfg;
    engine.rootContext()->setContextProperty("configManager", &cfg);

    engine.load(QUrl(QStringLiteral("qrc:/qt/qml/firstProject/Main.qml")));
    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}

#include "main.moc"   // cần cho class có Q_OBJECT khi viết trong main.cpp
