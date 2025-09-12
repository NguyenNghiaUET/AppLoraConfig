import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ApplicationWindow {
    visible: true
    width: 1000
    height: 1000
    title: "Device Configuration Manager"
    property real scaleFactor: Math.min(width / 1000, height / 1000)



    // Background with modern gradient
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: "#e3f2fd"
            } // Very light blue
            GradientStop {
                position: 0.5
                color: "#bbdefb"
            } // Soft blue
            GradientStop {
                position: 1.0
                color: "#90caf9"
            } // Light blue
        }
    }

    // Main container with subtle shadow
    Rectangle {
        anchors.fill: parent
        anchors.margins: 30 * scaleFactor
        radius: 28 * scaleFactor
        color: "#ffffff"

        // Shadow effect
        Rectangle {
            anchors.fill: parent
            anchors.topMargin: 6 * scaleFactor
            anchors.leftMargin: 6 * scaleFactor
            radius: 28 * scaleFactor
            color: "#000000"
            opacity: 0.06
            z: -1
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 35 * scaleFactor
            spacing: 25 * scaleFactor

            // Header with logo on left and title centered
            Rectangle {
                id: headerBar
                Layout.fillWidth: true
                Layout.preferredHeight: 90 * scaleFactor
                radius: 20 * scaleFactor
                gradient: Gradient {
                    GradientStop {
                        position: 0.0
                        color: "#1976d2"
                    } // Vibrant blue
                    GradientStop {
                        position: 1.0
                        color: "#1565c0"
                    } // Deep blue
                }
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 20 * scaleFactor
                    spacing: 20 * scaleFactor

                    // Logo trái
                    Item {
                        Layout.preferredWidth: 90 * scaleFactor
                        Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter

                        Image {
                            anchors.centerIn: parent
                            source: "qrc:/resources/images/sti.png"
                            width: parent.width
                            height: parent.width
                            fillMode: Image.PreserveAspectFit
                        }
                    }

                    // Text ở giữa
                    Text {
                        text: "⚙️ Device Configuration Manager"
                        font.pixelSize: 28 * scaleFactor
                        font.bold: true
                        font.family: "Roboto"
                        color: "#ffffff"
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    // Logo phải
                    Item {
                        Layout.preferredWidth: 160 * scaleFactor
                        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

                        Image {
                            anchors.centerIn: parent
                            source: "qrc:/resources/images/iot.png"
                            width: parent.width
                            height: parent.width * 2
                            fillMode: Image.PreserveAspectFit
                        }
                    }
                }

            }

            // Drive selection with smaller size
            RowLayout {
                spacing: 15 * scaleFactor
                Layout.fillWidth: parent / 40

                Text {
                    text: "Chọn ổ đĩa:"
                    font.pixelSize: 18 * scaleFactor
                    font.family: "Roboto"
                    color: "#263238"
                    Layout.alignment: Qt.AlignVCenter
                }

                ComboBox {
                    id: driveBox
                    model: configManager.listDrives()
                    Layout.fillWidth: parent.width
                    Layout.preferredHeight: 45 * scaleFactor
                    font.pixelSize: 18 * scaleFactor
                    font.family: "Roboto"
                    background: Rectangle {
                        radius: 12 * scaleFactor
                        color: "#ffffff"
                        border.color: "#bbdefb"
                        border.width: 1
                    }
                    onCurrentTextChanged: {
                        console.log("Selected drive:", currentText)
                    }
                }
            }

            Timer {
                id: refreshTimer
                interval: 2000
                repeat: true
                running: true
                onTriggered: {
                    driveBox.model = configManager.listDrives()
                }
            }

            // Custom Tab Bar
            Column {
                Layout.fillWidth: true
                spacing: 10 * scaleFactor

                // Row 1
                Rectangle {
                    width: parent.width
                    height: 50 * scaleFactor
                    radius: 12 * scaleFactor
                    color: "#f5f6fa"
                    Row {
                        anchors.fill: parent
                        anchors.margins: 5 * scaleFactor
                        spacing: 5 * scaleFactor
                        Repeater {
                            model: ["🛜 WiFi", "📡 MQTT", "🌐 Ethernet", "📟 RS485 Config", "🔢 RS485 Addr"]
                            Rectangle {
                                width: (parent.width - parent.spacing * 4) / 5
                                height: parent.height
                                radius: 10 * scaleFactor
                                color: tabBar.currentIndex === index ? "#1976d2" : "transparent"
                                border.color: tabBar.currentIndex === index ? "#0d47a1" : "#90a4ae"
                                border.width: tabBar.currentIndex === index ? 2 : 1
                                Behavior on color {
                                    ColorAnimation {
                                        duration: 200
                                    }
                                }
                                Behavior on border.color {
                                    ColorAnimation {
                                        duration: 200
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: tabBar.currentIndex = index
                                }
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData
                                    color: tabBar.currentIndex === index ? "#ffffff" : "#37474f"
                                    font.pixelSize: 18 * scaleFactor
                                    font.bold: tabBar.currentIndex === index
                                    font.family: "Roboto"
                                    wrapMode: Text.WordWrap
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    width: parent.width - 12 * scaleFactor
                                }
                            }
                        }
                    }
                }

                // Row 2
                Rectangle {
                    width: parent.width
                    height: 50 * scaleFactor
                    radius: 12 * scaleFactor
                    color: "#f5f6fa"
                    Row {
                        anchors.fill: parent
                        anchors.margins: 5 * scaleFactor
                        spacing: 5 * scaleFactor
                        Repeater {
                            model: ["📟 RS232 Config", "🔢 RS232 Addr", "🌍 TCP Addr", "🟢 Digital Input", "⚙️🖧 CAN"]
                            Rectangle {
                                width: (parent.width - parent.spacing * 4) / 5
                                height: parent.height
                                radius: 10 * scaleFactor
                                color: tabBar.currentIndex
                                       === (index + 5) ? "#1976d2" : "transparent"
                                border.color: tabBar.currentIndex
                                              === (index + 5) ? "#0d47a1" : "#90a4ae"
                                border.width: tabBar.currentIndex === (index + 5) ? 2 : 1
                                Behavior on color {
                                    ColorAnimation {
                                        duration: 200
                                    }
                                }
                                Behavior on border.color {
                                    ColorAnimation {
                                        duration: 200
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: tabBar.currentIndex = index + 5
                                }
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData
                                    color: tabBar.currentIndex
                                           === (index + 5) ? "#ffffff" : "#37474f"
                                    font.pixelSize: 18 * scaleFactor
                                    font.bold: tabBar.currentIndex === (index + 5)
                                    font.family: "Roboto"
                                    wrapMode: Text.WordWrap
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    width: parent.width - 12 * scaleFactor
                                }
                            }
                        }
                    }
                }

                // Hidden TabBar for logic
                TabBar {
                    id: tabBar
                    visible: false
                    Repeater {
                        model: 10
                        TabButton {}
                    }
                }
            }

            // Content Area
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 16 * scaleFactor
                color: "#ffffff"
                border.color: "#e0e7ff"
                border.width: 1

                StackLayout {
                    anchors.fill: parent
                    anchors.margins: 30 * scaleFactor
                    currentIndex: tabBar.currentIndex

                    // WiFi Tab
                    ScrollView {
                        Column {
                            width: parent.width
                            spacing: 20 * scaleFactor

                            Text {
                                text: "🛜 WiFi Configuration"
                                font.pixelSize: 22 * scaleFactor
                                font.bold: true
                                font.family: "Roboto"
                                color: "#263238"
                            }

                            GridLayout {
                                columns: 2
                                columnSpacing: 20 * scaleFactor
                                rowSpacing: 15 * scaleFactor
                                width: parent.width

                                Text {
                                    text: "SSID:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: wifiSSID
                                    placeholderText: "Enter WiFi SSID"
                                }

                                Text {
                                    text: "Password:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: wifiPW
                                    placeholderText: "Enter WiFi Password"
                                    echoMode: TextInput.Normal
                                }

                                Text {
                                    text: "IP Address:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: wifiIP
                                    placeholderText: "192.168.1.100"
                                }

                                Text {
                                    text: "Gateway:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: wifiGateway
                                    placeholderText: "192.168.1.1"
                                }

                                Text {
                                    text: "Subnet:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: wifiSubnet
                                    placeholderText: "255.255.255.0"
                                }

                                Text {
                                    text: "DNS:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: wifiDNS
                                    placeholderText: "8.8.8.8"
                                }
                            }

                            Row {
                                spacing: 20 * scaleFactor
                                anchors.horizontalCenter: parent.horizontalCenter
                                CustomButton {
                                    text: "📥 Load"
                                    onClicked: loadWifiConfig()
                                }
                                CustomButton {
                                    text: "💾 Save"
                                    onClicked: saveWifiConfig()
                                }
                            }
                        }
                    }

                    // MQTT Tab
                    ScrollView {
                        Column {
                            width: parent.width
                            spacing: 20 * scaleFactor

                            Text {
                                text: "📡 MQTT Configuration"
                                font.pixelSize: 22 * scaleFactor
                                font.bold: true
                                font.family: "Roboto"
                                color: "#263238"
                            }

                            GridLayout {
                                columns: 2
                                columnSpacing: 20 * scaleFactor
                                rowSpacing: 15 * scaleFactor
                                width: parent.width

                                Text {
                                    text: "Server:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: mqttServer
                                    placeholderText: "MQTT Server Address"
                                }

                                Text {
                                    text: "Port:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: mqttPort
                                    placeholderText: "1883"
                                }

                                Text {
                                    text: "Username:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: mqttUser
                                    placeholderText: "MQTT Username"
                                }

                                Text {
                                    text: "Password:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: mqttPW
                                    placeholderText: "MQTT Password"
                                    echoMode: TextInput.Normal
                                }

                                Text {
                                    text: "Sub Topic:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: mqttSubTopic
                                    placeholderText: "Subscribe Topic"
                                }

                                Text {
                                    text: "Pub Topic:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: mqttPubTopic
                                    placeholderText: "Publish Topic"
                                }

                                Text {
                                    text: "QoS:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: mqttQoS
                                    placeholderText: "0"
                                }

                                Text {
                                    text: "Keep Alive:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: mqttKeepAlive
                                    placeholderText: "60"
                                }
                            }

                            Row {
                                spacing: 20 * scaleFactor
                                anchors.horizontalCenter: parent.horizontalCenter
                                CustomButton {
                                    text: "📥 Load"
                                    onClicked: loadMqttConfig()
                                }
                                CustomButton {
                                    text: "💾 Save"
                                    onClicked: saveMqttConfig()
                                }
                            }
                        }
                    }

                    // Ethernet Tab
                    ScrollView {
                        Column {
                            width: parent.width
                            spacing: 20 * scaleFactor

                            Text {
                                text: "🌐 Ethernet Configuration"
                                font.pixelSize: 22 * scaleFactor
                                font.bold: true
                                font.family: "Roboto"
                                color: "#263238"
                            }

                            GridLayout {
                                columns: 2
                                columnSpacing: 20 * scaleFactor
                                rowSpacing: 15 * scaleFactor
                                width: parent.width

                                Text {
                                    text: "MAC Address:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: ethMAC
                                    placeholderText: "AA:BB:CC:DD:EE:FF"
                                }

                                Text {
                                    text: "IP Address:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: ethIP
                                    placeholderText: "192.168.1.100"
                                }

                                Text {
                                    text: "Gateway:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: ethGateway
                                    placeholderText: "192.168.1.100"
                                }

                                Text {
                                    text: "Subnet:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: ethSubnet
                                    placeholderText: "255.255.255.0"
                                }

                                Text {
                                    text: "DNS:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: ethDNS
                                    placeholderText: "8.8.8.8"
                                }
                            }

                            Row {
                                spacing: 20 * scaleFactor
                                anchors.horizontalCenter: parent.horizontalCenter
                                CustomButton {
                                    text: "📥 Load"
                                    onClicked: loadEthernetConfig()
                                }
                                CustomButton {
                                    text: "💾 Save"
                                    onClicked: saveEthernetConfig()
                                }
                            }
                        }
                    }

                    // RS485 Config Tab
                    ScrollView {
                        Column {
                            width: parent.width
                            spacing: 20 * scaleFactor
                            Text {
                                text: "💻⇄📟 RS485 Configuration"
                                font.pixelSize: 22 * scaleFactor
                                font.bold: true
                                font.family: "Roboto"
                                color: "#263238"
                            }
                            GridLayout {
                                columns: 2
                                columnSpacing: 20 * scaleFactor
                                rowSpacing: 15 * scaleFactor
                                width: parent.width
                                Text {
                                    text: "Baudrate:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }

                                CustomComboBox {
                                    id: rs485Baudrate
                                    model: ["600", "1200", "2400", "4800", "9600", "14400", "19200", "57600", "115200"]
                                    currentIndex: 8

                                    validator: IntValidator {
                                        bottom: 300
                                        top: 1000000
                                    }
                                }
                                Text {
                                    text: "Data size: "
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomComboBox {
                                    id: rs485DataBits
                                    model: ["4", "5", "6", "7", "8"]
                                    currentIndex: 4
                                }
                                Text {
                                    text: "Parity: "
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomComboBox {
                                    id: rs485Parity
                                    model: ["N", "E", "O"]
                                    currentIndex: 0
                                    editable: true
                                }
                                Text {
                                    text: "Stop Bits: "
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomComboBox {
                                    id: rs485StopBits
                                    model: ["1", "2"]
                                    currentIndex: 0
                                    editable: true
                                }

                                ////
                            }
                            Row {
                                spacing: 20 * scaleFactor
                                anchors.horizontalCenter: parent.horizontalCenter
                                CustomButton {
                                    text: "📥 Load"
                                    onClicked: loadRS485Config()
                                }
                                CustomButton {
                                    text: "💾 Save"
                                    onClicked: saveRS485Config()
                                }
                            }
                        }
                    }

                    // RS485 Addr Tab
                    ScrollView {
                        Column {
                            width: parent.width
                            spacing: 20 * scaleFactor
                            Text {
                                text: "🖧🔢 RS485 Address"
                                font.pixelSize: 22 * scaleFactor
                                font.bold: true
                                font.family: "Roboto"
                                color: "#263238"
                            }
                            GridLayout {
                                columns: 2
                                columnSpacing: 20 * scaleFactor
                                rowSpacing: 15 * scaleFactor
                                width: parent.width
                                Text {
                                    text: "Device ID:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: rs485ID
                                    placeholderText: "1"
                                }

                                Text {
                                    text: "Address:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: rs485Address
                                    placeholderText: "40001"
                                }

                                Text {
                                    text: "Quantity:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: rs485Quantity
                                    placeholderText: "2"
                                }
                            }
                            Row {
                                spacing: 20 * scaleFactor
                                anchors.horizontalCenter: parent.horizontalCenter
                                CustomButton {
                                    text: "📥 Load"
                                    onClicked: loadRS485Addr()
                                }
                                CustomButton {
                                    text: "💾 Save"
                                    onClicked: saveRS485Addr()
                                }
                            }
                        }
                    }

                    // RS232 Config Tab
                    ScrollView {
                        Column {
                            width: parent.width
                            spacing: 20 * scaleFactor
                            Text {
                                text: "💻⇄📟 RS232 Configuration"
                                font.pixelSize: 22 * scaleFactor
                                font.bold: true
                                font.family: "Roboto"
                                color: "#263238"
                            }
                            GridLayout {
                                columns: 2
                                columnSpacing: 20 * scaleFactor
                                rowSpacing: 15 * scaleFactor
                                width: parent.width
                                Text {
                                    text: "Baudrate:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomComboBox {
                                    id: rs232Baudrate
                                    model: ["600", "1200", "2400", "4800", "9600", "14400", "19200", "57600", "115200"]
                                    currentIndex: 8

                                    validator: IntValidator {
                                        bottom: 300
                                        top: 1000000
                                    }
                                }
                                Text {
                                    text: "Data size: "
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomComboBox {
                                    id: rs232DataBits
                                    model: ["4", "5", "6", "7", "8"]
                                    currentIndex: 4
                                }
                                Text {
                                    text: "Parity: "
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }

                                CustomComboBox {
                                    id: rs232Parity
                                    model: ["N", "E", "O"]
                                    currentIndex: 0
                                    editable: true
                                }
                                Text {
                                    text: "Stop Bits: "
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomComboBox {
                                    id: rs232StopBits
                                    model: ["1", "2"]
                                    currentIndex: 0
                                    editable: true
                                }
                                ////end rs232 config
                            }
                            Row {
                                spacing: 20 * scaleFactor
                                anchors.horizontalCenter: parent.horizontalCenter
                                CustomButton {
                                    text: "📥 Load"
                                    onClicked: loadRS232Config()
                                }
                                CustomButton {
                                    text: "💾 Save"
                                    onClicked: saveRS232Config()
                                }
                            }
                        }
                    }

                    // RS232 Addr Tab
                    ScrollView {
                        Column {
                            width: parent.width
                            spacing: 20 * scaleFactor
                            Text {
                                text: "🖧🔢 RS232 Address"
                                font.pixelSize: 22 * scaleFactor
                                font.bold: true
                                font.family: "Roboto"
                                color: "#263238"
                            }
                            GridLayout {
                                columns: 2
                                columnSpacing: 20 * scaleFactor
                                rowSpacing: 15 * scaleFactor
                                width: parent.width
                                Text {
                                    text: "Device ID:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: rs232ID
                                    placeholderText: "1"
                                }

                                Text {
                                    text: "Address List:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: rs232Address
                                    placeholderText: "40001,40002"
                                }

                                Text {
                                    text: "Quantity List:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: rs232Quantity
                                    placeholderText: "2,1"
                                }
                            }
                            Row {
                                spacing: 20 * scaleFactor
                                anchors.horizontalCenter: parent.horizontalCenter
                                CustomButton {
                                    text: "📥 Load"
                                    onClicked: loadRS232Addr()
                                }
                                CustomButton {
                                    text: "💾 Save"
                                    onClicked: saveRS232Addr()
                                }
                            }
                        }
                    }

                    // TCP Addr Tab
                    ScrollView {
                        Column {
                            width: parent.width
                            spacing: 20 * scaleFactor
                            Text {
                                text: "🌍 TCP Address"
                                font.pixelSize: 22 * scaleFactor
                                font.bold: true
                                font.family: "Roboto"
                                color: "#263238"
                            }
                            GridLayout {
                                columns: 2
                                columnSpacing: 20 * scaleFactor
                                rowSpacing: 15 * scaleFactor
                                width: parent.width
                                Text {
                                    text: "IP Address:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: tcpIP
                                    placeholderText: "192.168.1.150"
                                }

                                Text {
                                    text: "Port:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: tcpPort
                                    placeholderText: "8000"
                                }

                                Text {
                                    text: "Address List:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: tcpAddress
                                    placeholderText: "40001,40002,40003"
                                }

                                Text {
                                    text: "Quantity List:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: tcpQuantity
                                    placeholderText: "1,1,5"
                                }
                            }
                            Row {
                                spacing: 20 * scaleFactor
                                anchors.horizontalCenter: parent.horizontalCenter
                                CustomButton {
                                    text: "📥 Load"
                                    onClicked: loadTcpAddrConfig()
                                }
                                CustomButton {
                                    text: "💾 Save"
                                    onClicked: saveTcpAddrConfig()
                                }
                            }
                        }
                    }

                    // Digital Input Tab
                    ScrollView {
                        Column {
                            width: parent.width
                            spacing: 20 * scaleFactor
                            Text {
                                text: "🟢 Digital Input Config"
                                font.pixelSize: 22 * scaleFactor
                                font.bold: true
                                font.family: "Roboto"
                                color: "#263238"
                            }
                            GridLayout {
                                columns: 2
                                columnSpacing: 20 * scaleFactor
                                rowSpacing: 15 * scaleFactor
                                width: parent.width
                                Text {
                                    text: "Mode Digital Input:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: digitalMode
                                    placeholderText: "1"
                                }
                            }
                            Row {
                                spacing: 20 * scaleFactor
                                anchors.horizontalCenter: parent.horizontalCenter
                                CustomButton {
                                    text: "📥 Load"
                                    onClicked: loadDigitalInputConfig()
                                }
                                CustomButton {
                                    text: "💾 Save"
                                    onClicked: saveDigitalInputConfig()
                                }
                            }
                        }
                    }

                    // CAN Tab
                    ScrollView {
                        Column {
                            width: parent.width
                            spacing: 20 * scaleFactor
                            Text {
                                text: "⚙️🖧 CAN Configuration"
                                font.pixelSize: 22 * scaleFactor
                                font.bold: true
                                font.family: "Roboto"
                                color: "#263238"
                            }
                            GridLayout {
                                columns: 2
                                columnSpacing: 20 * scaleFactor
                                rowSpacing: 15 * scaleFactor
                                width: parent.width
                                Text {
                                    text: "Baudrate:"
                                    color: "#546e7a"
                                    font.bold: true
                                    font.family: "Roboto"
                                    font.pixelSize: 18 * scaleFactor
                                }
                                CustomTextField {
                                    id: canBaud
                                    placeholderText: "500"
                                }
                            }
                            Row {
                                spacing: 20 * scaleFactor
                                anchors.horizontalCenter: parent.horizontalCenter
                                CustomButton {
                                    text: "📥 Load"
                                    onClicked: loadCanConfig()
                                }
                                CustomButton {
                                    text: "💾 Save"
                                    onClicked: saveCanConfig()
                                }
                            }
                        }
                    }
                }
            }
        }
        Rectangle {
            id: alertBox
            width: Math.min(parent.width * 0.4, 200 * scaleFactor)
            height: width  // Tạo hình vuông hoàn hảo
            anchors.centerIn: parent
            color: bgColor
            radius: 8 * scaleFactor
            visible: false
            opacity: 0

            property string message: ""
            property color bgColor: "#4CAF50"
            property string iconText: "✓"

            // Shadow effect
            Rectangle {
                anchors.fill: parent
                anchors.margins: -3
                color: "transparent"
                radius: parent.radius + 3
                border.color: "#40000000"
                border.width: 2
                z: -1
            }

            // Outer glow effect
            Rectangle {
                anchors.fill: parent
                anchors.margins: -6
                color: "transparent"
                radius: parent.radius + 6
                border.color: "#30000000"
                border.width: 1
                z: -2
            }

            // Gradient background
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: "transparent"

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: alertBox.bgColor
                    opacity: 0.9
                }

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: "white"
                    opacity: 0.1
                }
            }

            // Icon
            Text {
                id: iconText
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: parent.height * 0.2
                text: alertBox.iconText
                color: "white"
                font.pixelSize: parent.width * 0.25
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
            }

            // Message text
            Text {
                id: messageText
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: parent.height * 0.15
                text: alertBox.message
                color: "white"
                font.pixelSize: 12 * scaleFactor
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                width: parent.width - 10 * scaleFactor
                maximumLineCount: 3
                elide: Text.ElideRight
            }

            // Show animation
            Behavior on opacity {
                NumberAnimation {
                    duration: 300
                    easing.type: Easing.OutQuad
                }
            }

            // Scale animation when showing
            property real scaleValue: visible ? 1.0 : 0.8
            transform: Scale {
                origin.x: alertBox.width / 2
                origin.y: alertBox.height / 2
                xScale: alertBox.scaleValue
                yScale: alertBox.scaleValue
            }

            Behavior on scaleValue {
                NumberAnimation { duration: 300; easing.type: Easing.OutBack }
            }

            // Functions to show/hide alert
            function showAlert(msg, color, icon) {
                message = msg || "Alert!"
                bgColor = color || "#4CAF50"

                // Set icon based on type or auto-detect
                if (icon) {
                    alertBox.iconText = icon
                } else {
                    if (color === "#4CAF50" || !color) alertBox.iconText = "✓"  // Success - green
                    else if (color === "#F44336") alertBox.iconText = "✕"       // Error - red
                    else if (color === "#FF9800") alertBox.iconText = "⚠"       // Warning - orange
                    else if (color === "#2196F3") alertBox.iconText = "i"       // Info - blue
                    else alertBox.iconText = "●"                                // Default
                }

                visible = true
                opacity = 1.0
                hideTimer.restart()
            }

            function hideAlert() {
                opacity = 0
                hideTimer.stop()
                // Delay setting visible to false for smooth animation
                hideDelayTimer.start()
            }

            // Auto hide timer
            Timer {
                id: hideTimer
                interval: 1000
                onTriggered: alertBox.hideAlert()
            }

            // Hide delay timer for smooth animation
            Timer {
                id: hideDelayTimer
                interval: 300
                onTriggered: alertBox.visible = false
            }

            // Click to dismiss
            MouseArea {
                anchors.fill: parent
                onClicked: alertBox.hideAlert()
            }
        }
    }

    // Custom TextField Component with clearer border
    component CustomTextField: TextField {
        height: 50 * scaleFactor
        Layout.fillWidth: true
        color: "#263238"
        font.pixelSize: 18 * scaleFactor
        font.family: "Roboto"
        leftPadding: 25 * scaleFactor
        rightPadding: 25 * scaleFactor

        background: Rectangle {
            radius: 12 * scaleFactor
            color: "#ffffff"
            border.color: parent.activeFocus ? "#1976d2" : "#90a4ae"
            border.width: parent.activeFocus ? 2 : 1.5

            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 3 * scaleFactor
                radius: 12 * scaleFactor
                color: "#00000008"
                z: -1
            }

            Behavior on border.color {
                ColorAnimation {
                    duration: 200
                }
            }
        }
    }
    // Custom ComboBox
    component CustomComboBox: ComboBox {
        height: 50 * scaleFactor
        Layout.fillWidth: true
        font.pixelSize: 18 * scaleFactor
        font.family: "Roboto"
        editable: true // ✅ cho phép nhập tay

        background: Rectangle {
            radius: 12 * scaleFactor
            color: "#ffffff"
            border.color: parent.activeFocus ? "#1976d2" : "#90a4ae"
            border.width: parent.activeFocus ? 2 : 1.5

            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 3 * scaleFactor
                radius: 12 * scaleFactor
                color: "#00000008"
                z: -1
            }

            Behavior on border.color {
                ColorAnimation {
                    duration: 200
                }
            }
        }

        // // ✅ Thêm mũi tên xuống
        // indicator: Text {
        //     text: "▼"   // Unicode arrow, có thể đổi thành "▾" hoặc icon
        //     color: "#546e7a"
        //     font.pixelSize: 16 * scaleFactor
        //     anchors.right: parent.right
        //     anchors.rightMargin: 12 * scaleFactor
        //     anchors.verticalCenter: parent.verticalCenter
        // }
    }

    ////
    // Custom Button Component
    component CustomButton: Button {
        height: 55 * scaleFactor
        width: 160 * scaleFactor
        font.pixelSize: 18 * scaleFactor
        font.bold: true
        font.family: "Roboto"

        background: Rectangle {
            radius: 12 * scaleFactor
            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: parent.parent.pressed ? "#1565c0" : (parent.parent.hovered ? "#42a5f5" : "#1976d2")
                }
                GradientStop {
                    position: 1.0
                    color: parent.parent.pressed ? "#0d47a1" : (parent.parent.hovered ? "#2196f3" : "#1565c0")
                }
            }

            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 4 * scaleFactor
                radius: 12 * scaleFactor
                color: "#00000020"
                z: -1
            }

            Behavior on color {
                ColorAnimation {
                    duration: 200
                }
            }
        }

        contentItem: Text {
            text: parent.text
            font: parent.font
            color: "#ffffff"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        Behavior on scale {
            NumberAnimation {
                duration: 150
            }
        }
        onPressed: scale = 0.95
        onReleased: scale = 1.0
    }
    // JavaScript Functions
    function loadWifiConfig() {
        var path = driveBox.currentText + "wifi.txt"
        var config = configManager.loadConfig(path)

        if (config && typeof config === "object") {
            wifiSSID.text    = config["ssid"] || ""
            wifiPW.text      = config["pw"] || ""
            wifiIP.text      = config["ip"] || ""
            wifiGateway.text = config["gateway"] || ""
            wifiSubnet.text  = config["subnet"] || ""
            wifiDNS.text     = config["dns"] || ""
            console.log("Load WiFi OK:", path, JSON.stringify(config))
        } else {
            console.log("Load WiFi FAIL:", path, config)
        }
    }


    function saveWifiConfig() {
        var cfg = {
            "ssid": wifiSSID.text,
            "pw": wifiPW.text,
            "ip": wifiIP.text,
            "gateway": wifiGateway.text,
            "subnet": wifiSubnet.text,
            "dns": wifiDNS.text
        }
        var path = driveBox.currentText + "wifi.txt"
        var ok = configManager.saveConfig(path, cfg)
        if (ok) {
            alertBox.showAlert("Config OK", "#4CAF50", "✓")
        } else {
            alertBox.showAlert("Config Fail", "#F44336", "✕")
        }
        console.log("Save WiFi:", ok, "->", path)
    }


    function loadMqttConfig() {
        var path = driveBox.currentText + "mqtt.json"
        var config = configManager.loadConfig(path)

        if (config && typeof config === "object") {
            mqttServer.text     = config["server"] || ""
            mqttPort.text       = config["port"]   || ""
            mqttUser.text       = config["user"]   || ""
            mqttPW.text         = config["pw"]     || ""
            mqttSubTopic.text   = config["subTopic"] || ""
            mqttPubTopic.text   = config["pubTopic"] || ""
            mqttQoS.text        = config["qoS"] || ""
            mqttKeepAlive.text  = config["keepAlive"] || ""
            console.log("Load MQTT OK:", path, JSON.stringify(config))
        } else {
            console.log("Load MQTT FAIL:", path, config)
        }
    }

    function saveMqttConfig() {
        var cfg = {
            "server": mqttServer.text,
            "port": parseInt(mqttPort.text),
            "user": mqttUser.text,
            "pw": mqttPW.text,
            "subTopic": mqttSubTopic.text,
            "pubTopic": mqttPubTopic.text,
            "qoS": parseInt(mqttQoS.text),
            "keepAlive": parseInt(mqttKeepAlive.text)
        }
        var path = driveBox.currentText + "mqtt.json"
        var ok = configManager.saveConfig(path, cfg)
        if (ok) {
            alertBox.showAlert("Config OK", "#4CAF50", "✓")
        } else {
            alertBox.showAlert("Config Fail", "#F44336", "✕")
        }
        console.log("Save MQTT:", ok, "->", path)
    }


    function loadEthernetConfig() {
        var path = driveBox.currentText + "ethernet.json"
        var config = configManager.loadConfig(path)

        if (config && typeof config === "object") {
            ethMAC.text     = config["mac"] || ""
            ethIP.text      = config["ip"] || ""
            ethGateway.text = config["gateway"] || ""
            ethSubnet.text  = config["subnet"] || ""
            ethDNS.text     = config["dns"] || ""
            console.log("Load Ethernet OK:", path, JSON.stringify(config))
        } else {
            console.log("Load Ethernet FAIL:", path, config)
        }
    }
    function saveEthernetConfig() {
        var cfg = {
            "mac": ethMAC.text,
            "ip": ethIP.text,
            "gateway": ethGateway.text,
            "subnet": ethSubnet.text,
            "dns": ethDNS.text
        }
        var path = driveBox.currentText + "ethernet.json"
        var ok = configManager.saveConfig(path, cfg)
        if (ok) {
            alertBox.showAlert("Config OK", "#4CAF50", "✓")
        } else {
            alertBox.showAlert("Config Fail", "#F44336", "✕")
        }
        console.log("Save Ethernet:", ok, "->", path)
    }

    function saveRS485Config() {
        var serialCfg = rs485DataBits.currentText + rs485Parity.currentText + rs485StopBits.currentText
        var cfg = {
            "baudRate": parseInt(rs485Baudrate.currentText),
            "serialConfig": serialCfg
        }

        var path = driveBox.currentText
        if (!path.endsWith("/"))
            path += "/"
        path += "rs485Config.json"

        // ✅ Nếu configManager cần string thì JSON.stringify(cfg)
        var ok = configManager.saveConfig(path, cfg)
        if (ok) {
            alertBox.showAlert("Config OK", "#4CAF50", "✓")
        } else {
            alertBox.showAlert("Config Fail", "#F44336", "✕")
        }
        console.log("Save RS485 Config:", ok, "->", path, JSON.stringify(cfg))
    }


    function loadRS485Config() {
        var path = driveBox.currentText
        if (!path.endsWith("/")) path += "/"
        path += "rs485Config.json"

        var config = configManager.loadConfig(path)

        if (config && typeof config === "object") {
            rs485Baudrate.editText = (config["baudRate"] || "9600").toString()

            var serialCfg = (config["serialConfig"] || "8N1").toString().trim()
            var dataBit = serialCfg.charAt(0)
            var parity  = serialCfg.charAt(1)
            var stopBit = serialCfg.charAt(2)

            var idx = rs485DataBits.model.indexOf(dataBit)
            rs485DataBits.currentIndex = (idx >= 0 ? idx : 0)

            idx = rs485Parity.model.indexOf(parity)
            rs485Parity.currentIndex = (idx >= 0 ? idx : 0)

            idx = rs485StopBits.model.indexOf(stopBit)
            rs485StopBits.currentIndex = (idx >= 0 ? idx : 0)

            console.log("Load RS485 OK:", path, JSON.stringify(config))
        } else {
            console.log("Load RS485 FAIL:", path, config)
        }
    }

    function loadRS485Addr() {
        var path = driveBox.currentText + "rs485Addr.json"
        var config = configManager.loadConfig(path)

        if (config && typeof config === "object") {
            rs485ID.text       = config["id"] || ""
            rs485Address.text  = config["address"] || ""
            rs485Quantity.text = config["quantity"] || ""
            console.log("Load RS485 Addr OK:", path, JSON.stringify(config))
        } else {
            console.log("Load RS485 Addr FAIL:", path, config)
        }
    }

    function saveRS485Addr() {
        var cfg = {
            "id": parseInt(rs485ID.text),
            "address": parseInt(rs485Address.text),
            "quantity": parseInt(rs485Quantity.text)
        }
        var path = driveBox.currentText + "rs485Addr.json"
        var ok = configManager.saveConfig(path, cfg)
        if (ok) {
            alertBox.showAlert("Config OK", "#4CAF50", "✓")
        } else {
            alertBox.showAlert("Config Fail", "#F44336", "✕")
        }
        console.log("Save RS485 Addr:", ok, "->", path)
    }

    function saveRS232Config() {
        var serialCfg = rs232DataBits.currentText + rs232Parity.currentText + rs232StopBits.currentText
        var cfg = {
            "baudRate": parseInt(rs232Baudrate.currentText),
            "serialConfig": serialCfg
        }

        var path = driveBox.currentText
        if (!path.endsWith("/"))
            path += "/"
        path += "rs232Config.json"

        var ok = configManager.saveConfig(path, cfg)
        if (ok) {
            alertBox.showAlert("Config OK", "#4CAF50", "✓")
        } else {
            alertBox.showAlert("Config Fail", "#F44336", "✕")
        }
        console.log("Save RS232 Config:", ok, "->", path, JSON.stringify(cfg))
    }

    function loadRS232Config() {
        var path = driveBox.currentText
        if (!path.endsWith("/")) path += "/"
        path += "rs232Config.json"

        var config = configManager.loadConfig(path)

        if (config && typeof config === "object") {
            rs232Baudrate.editText = (config["baudRate"] || "9600").toString()

            var serialCfg = (config["serialConfig"] || "8N1").toString().trim()
            var dataBit = serialCfg.charAt(0)
            var parity  = serialCfg.charAt(1)
            var stopBit = serialCfg.charAt(2)

            var idx = rs232DataBits.model.indexOf(dataBit)
            rs232DataBits.currentIndex = (idx >= 0 ? idx : 0)

            idx = rs232Parity.model.indexOf(parity)
            rs232Parity.currentIndex = (idx >= 0 ? idx : 0)

            idx = rs232StopBits.model.indexOf(stopBit)
            rs232StopBits.currentIndex = (idx >= 0 ? idx : 0)

            console.log("Load RS232 OK:", path, JSON.stringify(config))
        } else {
            console.log("Load RS232 FAIL:", path, config)
        }
    }

    function loadRS232Addr() {
        var path = driveBox.currentText + "rs232Addr.json"
        var config = configManager.loadConfig(path)

        if (config && typeof config === "object") {
            rs232ID.text       = config["id"] || ""
            rs232Address.text  = config["address"] ? config["address"].join(",") : ""
            rs232Quantity.text = config["quantity"] ? config["quantity"].join(",") : ""
            console.log("Load RS232 Addr OK:", path, JSON.stringify(config))
        } else {
            console.log("Load RS232 Addr FAIL:", path, config)
        }
    }

    function saveRS232Addr() {
        var cfg = {
            "id": parseInt(rs232ID.text),
            "address": rs232Address.text.split(",").map(Number),
            "quantity": rs232Quantity.text.split(",").map(Number)
        }
        var path = driveBox.currentText + "rs232Addr.json"
        var ok = configManager.saveConfig(path, cfg)
        if (ok) {
            alertBox.showAlert("Config OK", "#4CAF50", "✓")
        } else {
            alertBox.showAlert("Config Fail", "#F44336", "✕")
        }
        console.log("Save RS232 Addr:", ok, "->", path)
    }

    function loadTcpAddrConfig() {
        var path = driveBox.currentText + "tcpAddr.json"
        var config = configManager.loadConfig(path)

        if (config && typeof config === "object") {
            tcpIP.text       = config["ip"] || ""
            tcpPort.text     = config["port"] || ""
            tcpAddress.text  = config["address"] ? config["address"].join(",") : ""
            tcpQuantity.text = config["quantity"] ? config["quantity"].join(",") : ""
            console.log("Load TCP Addr OK:", path, JSON.stringify(config))
        } else {
            console.log("Load TCP Addr FAIL:", path, config)
        }
    }

    function saveTcpAddrConfig() {
        var cfg = {
            "ip": tcpIP.text,
            "port": parseInt(tcpPort.text),
            "address": tcpAddress.text.split(",").map(Number),
            "quantity": tcpQuantity.text.split(",").map(Number)
        }
        var path = driveBox.currentText + "tcpAddr.json"
        var ok = configManager.saveConfig(path, cfg)
        if (ok) {
            alertBox.showAlert("Config OK", "#4CAF50", "✓")
        } else {
            alertBox.showAlert("Config Fail", "#F44336", "✕")
        }
        console.log("Save TCP Addr:", ok, "->", path)
    }
    function loadDigitalInputConfig() {
        var path = driveBox.currentText + "digitalInputConfig.json"
        var config = configManager.loadConfig(path)

        if (config && typeof config === "object" && Object.keys(config).length > 0) {
            digitalMode.text = config["modeDigitalInput"] || ""
            console.log("Load Digital Input OK:", path, JSON.stringify(config))
        } else {
            digitalMode.text = ""
            console.log("Load Digital Input FAIL:", path, config)
        }
    }

    function saveDigitalInputConfig() {
        var cfg = {
            "modeDigitalInput": parseInt(digitalMode.text)
        }
        var path = driveBox.currentText + "digitalInputConfig.json"
        var ok = configManager.saveConfig(path, cfg)
        if (ok) {
            alertBox.showAlert("Config OK", "#4CAF50", "✓")
        } else {
            alertBox.showAlert("Config Fail", "#F44336", "✕")
        }
        console.log("Save Digital Input:", ok, "->", path)
    }

    function loadCanConfig() {
        var path = driveBox.currentText + "can.json"
        var config = configManager.loadConfig(path)

        if (config && typeof config === "object") {
            canBaud.text = config["baudRate"] || ""
            console.log("Load CAN OK:", path, JSON.stringify(config))
        } else {
            console.log("Load CAN FAIL:", path, config)
        }
    }
    function saveCanConfig() {
        var cfg = {
            "baudRate": parseInt(canBaud.text)
        }
        var path = driveBox.currentText + "can.json"
        var ok = configManager.saveConfig(path, cfg)
        if (ok) {
            alertBox.showAlert("Config OK", "#4CAF50", "✓")
        } else {
            alertBox.showAlert("Config Fail", "#F44336", "✕")
        }
        console.log("Save CAN:", ok, "->", path)
    }

}
