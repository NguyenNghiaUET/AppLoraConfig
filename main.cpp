#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QSerialPort>
#include <QSerialPortInfo>
#include <QTcpSocket>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QUrlQuery>
#include <QJsonDocument>
#include <QJsonObject>
#include <QTime>
#include <QDebug>

class DeviceManager : public QObject {
    Q_OBJECT
public:
    explicit DeviceManager(QObject *parent = nullptr)
        : QObject(parent), m_serialPort(nullptr), m_tcpSocket(nullptr),
        m_manager(new QNetworkAccessManager(this)), m_connected(false),
        m_currentProtocol("Serial") {}

    ~DeviceManager() { disconnectFromDevice(); }

    // === Hàm format log cho đẹp, căn cột
    QString formatLog(const QString &status, const QString &msg) {
        QString time = QTime::currentTime().toString("HH:mm:ss");
        QString paddedStatus = status.leftJustified(12, ' '); // căn lề trái, rộng 12 ký tự
        return QString("[%1]  %2  %3").arg(time).arg(paddedStatus).arg(msg);
    }

    // === Lấy danh sách port/endpoints
    Q_INVOKABLE QStringList getAvailablePorts(const QString &protocol) {
        QStringList portList;
        if (protocol == "Serial") {
            const auto infos = QSerialPortInfo::availablePorts();
            for (const QSerialPortInfo &info : infos)
                portList << info.portName();
        } else if (protocol == "TCP/IP") {
            portList << "192.168.1.54:1234"; // mẫu
        } else if (protocol == "HTTP") {
            portList << "192.168.1.54:80";   // mẫu
        }
        return portList;
    }

    // === Kết nối thiết bị
    Q_INVOKABLE bool connectToDevice(const QString &protocol, const QString &port, int baudRate = 9600) {
        disconnectFromDevice();
        m_currentProtocol = protocol;
        qDebug() << "🔌 Connecting:" << protocol << port;

        if (protocol == "Serial") {
            m_serialPort = new QSerialPort(this);
            m_serialPort->setPortName(port);
            m_serialPort->setBaudRate(baudRate > 0 ? baudRate : 9600);
            m_serialPort->setDataBits(QSerialPort::Data8);
            m_serialPort->setParity(QSerialPort::NoParity);
            m_serialPort->setStopBits(QSerialPort::OneStop);
            m_serialPort->setFlowControl(QSerialPort::NoFlowControl);

            m_connected = m_serialPort->open(QIODevice::ReadWrite);
            if (m_connected) {
                connect(m_serialPort, &QSerialPort::readyRead, this, &DeviceManager::readSerialData);
                m_serialPort->clear();
                emit dataReceived(formatLog("CONNECTED", "🟢"));
            } else {
                emit dataReceived(formatLog("ERROR", "❌ Failed to open " + port));
                delete m_serialPort; m_serialPort = nullptr;
            }
        } else if (protocol == "TCP/IP") {
            QStringList hp = port.split(":");
            QString host = hp[0];
            int portNum = hp.size() > 1 ? hp[1].toInt() : 1234;
            m_tcpSocket = new QTcpSocket(this);
            m_tcpSocket->connectToHost(host, portNum);
            m_connected = m_tcpSocket->waitForConnected(3000);
            if (m_connected) {
                connect(m_tcpSocket, &QTcpSocket::readyRead, this, &DeviceManager::readTcpData);
                connect(m_tcpSocket, &QTcpSocket::disconnected, this, &DeviceManager::handleDisconnect);
                emit dataReceived(formatLog("CONNECTED", "🌐 TCP"));
            } else {
                emit dataReceived(formatLog("ERROR", "❌ TCP Connect failed"));
                delete m_tcpSocket; m_tcpSocket = nullptr;
            }
        } else if (protocol == "HTTP") {
            QStringList hp = port.split(":");
            QString host = hp[0];
            int portNum = hp.size() > 1 ? hp[1].toInt() : 80;
            m_host = QString("http://%1:%2").arg(host).arg(portNum);
            QNetworkRequest req(QUrl(m_host + "/ping"));
            QNetworkReply *reply = m_manager->get(req);
            connect(reply, &QNetworkReply::finished, this, [=]() {
                m_connected = (reply->error() == QNetworkReply::NoError);
                emit connectionStatusChanged(m_connected);
                emit dataReceived(formatLog(m_connected ? "CONNECTED" : "ERROR",
                                            m_connected ? "🌐 HTTP" : "❌ HTTP Connect failed"));
                reply->deleteLater();
            });
            return true;
        }
        emit connectionStatusChanged(m_connected);
        return m_connected;
    }

    Q_INVOKABLE void disconnectFromDevice() {
        if (m_serialPort) { m_serialPort->close(); delete m_serialPort; m_serialPort = nullptr; }
        if (m_tcpSocket)  { m_tcpSocket->close(); delete m_tcpSocket; m_tcpSocket = nullptr; }
        if (m_connected) {
            m_connected = false;
            emit connectionStatusChanged(false);
            emit dataReceived(formatLog("DISCONNECTED", "🔴"));
        }
    }

    Q_INVOKABLE void sendLine(const QString &data) { sendData(data); }

    Q_INVOKABLE void sendConfig(QString deviceID,
                                QString addh, QString addl,
                                QString sped, QString chan, QString option,
                                QString baud232, QString baud485,
                                QString frame232, QString frame485) {
        QJsonObject cfg;
        cfg["device_id"] = deviceID.toInt();
        cfg["addr_high"] = addh.toInt(nullptr, 16);
        cfg["addr_low"]  = addl.toInt(nullptr, 16);
        cfg["speed"]     = sped.toInt(nullptr, 16);
        cfg["channel"]   = chan.toInt();
        cfg["option"]    = option.toInt(nullptr, 16);
        cfg["rs232_baud"]= baud232.toInt();
        cfg["rs485_baud"]= baud485.toInt();
        cfg["frame_232"] = frame232;
        cfg["frame_485"] = frame485;

        QJsonDocument doc(cfg);
        QString json = QString::fromUtf8(doc.toJson(QJsonDocument::Compact));

        sendData(json);
        emit dataReceived("LORA CONFIG: " + json);
    }

signals:
    void dataReceived(const QString &data);
    void connectionStatusChanged(bool connected);
    void statusReceived(bool success);

private slots:
    void readSerialData() {
        QByteArray data = m_serialPort->readAll();
        QString strData = QString::fromUtf8(data);

        // In log trực tiếp ra Data Communication
       // emit dataReceived(formatLog("📩",strData));
        emit dataReceived(formatLog("Data Received 📩", strData));

        // Nếu muốn parse JSON thì vẫn giữ nguyên
        QJsonParseError parseError;
        QJsonDocument doc = QJsonDocument::fromJson(strData.toUtf8(), &parseError);

        if (parseError.error == QJsonParseError::NoError && doc.isObject()) {
            QJsonObject obj = doc.object();
            if (obj.contains("status")) {
                QString status = obj["status"].toString();
                if (status == "success") {
                    emit statusReceived(true);
                } else if (status == "error") {
                    emit statusReceived(false);
                }
            }
        }
    }

    void readTcpData() {
        QByteArray data = m_tcpSocket->readAll();
        emit dataReceived(formatLog("TCP-IN", QString::fromUtf8(data)));
    }
    void handleDisconnect() { disconnectFromDevice(); }

private:
    void sendData(const QString &data) {
        if (!m_connected) return;
        if (m_currentProtocol == "Serial" && m_serialPort) {
            m_serialPort->write(data.toUtf8() + "\n");
        } else if (m_currentProtocol == "TCP/IP" && m_tcpSocket) {
            m_tcpSocket->write(data.toUtf8() + "\n"); m_tcpSocket->flush();
        } else if (m_currentProtocol == "HTTP") {
            QNetworkRequest req(QUrl(m_host + "/command"));
            req.setHeader(QNetworkRequest::ContentTypeHeader, "application/x-www-form-urlencoded");
            QUrlQuery q; q.addQueryItem("data", data);
            m_manager->post(req, q.toString(QUrl::FullyEncoded).toUtf8());
        }
    }

    QSerialPort *m_serialPort;
    QTcpSocket *m_tcpSocket;
    QNetworkAccessManager *m_manager;
    QString m_host;
    bool m_connected;
    QString m_currentProtocol;
};

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    DeviceManager dev;
    engine.rootContext()->setContextProperty("device", &dev);
    engine.load(QUrl(QStringLiteral("qrc:/qt/qml/firstProject/Main.qml")));
    if (engine.rootObjects().isEmpty()) return -1;
    return app.exec();
}

#include "main.moc"
