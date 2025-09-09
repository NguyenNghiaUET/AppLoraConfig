import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ApplicationWindow {
    Timer {
        id: refreshTimer
        interval: 2000
        repeat: true

        onTriggered: {
            var ports = device.getAvailablePorts(selectedProtocol)

            // lấy cổng hiện tại
            var oldPort = portCombo.currentText

            // so sánh model cũ và mới
            var needUpdate = false
            if (ports.length !== portCombo.model.length) {
                needUpdate = true
            } else {
                for (var i = 0; i < ports.length; i++) {
                    if (ports[i] !== portCombo.model[i]) {
                        needUpdate = true
                        break
                    }
                }
            }

            if (needUpdate) {
                portCombo.model = ports

                // ⭐ nếu đang kết nối thì giữ lại cổng cũ
                if (isConnected) {
                    var idx = ports.indexOf(oldPort)
                    if (idx >= 0) {
                        portCombo.currentIndex = idx   // vẫn giữ COM cũ
                    }
                }
            }
        }
    }

    id: root
    visible: true
    width: 1100
    height: 760
    title: "LoRa Configuration Tool - Modern Interface"

    minimumWidth: 1100
    maximumWidth: 1100
    minimumHeight: 760
    maximumHeight: 760

    property bool isConnected: false
    property string selectedProtocol: "Serial"

    property var devID
    property var addh
    property var addl
    property var sped
    property var chan
    property var option
    property var baud232
    property var baud485
    property var frame232
    property var frame485

    // ===== Background =====
    Rectangle {
        anchors.fill: parent
        color: "#E3F2FD"
    }

    // ===== Header với Logo =====
    Rectangle {
        id: headerBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 80
        color: "#1976D2"
        radius: 0

        // Gradient background cho header
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#1976D2" }
            GradientStop { position: 1.0; color: "#1565C0" }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 20

            // Logo
            Image {
                source: "qrc:/resources/images/sti.png"
                Layout.preferredWidth: 60
                Layout.preferredHeight: 60
                fillMode: Image.PreserveAspectFit

                // Hiệu ứng shadow cho logo
                // Rectangle {
                //     anchors.fill: parent
                //     anchors.margins: -2
                //     color: "transparent"
                //     border.color: "white"
                //     border.width: 1
                //     radius: 8
                //     opacity: 0.3
                //     z: -1
                // }
            }

            // Title và subtitle
            ColumnLayout {
                spacing: 2
                Layout.fillWidth: true

                Label {
                    text: "LoRa Configuration Tool"
                    font.bold: true
                    font.pointSize: 18
                    color: "white"
                    Layout.fillWidth: true
                }

                // Label {
                //     text: "STI"
                //     font.pointSize: 12
                //     color: "#E3F2FD"
                //     opacity: 0.9
                //     Layout.fillWidth: true
                // }
            }

            // Status indicator trong header
            Rectangle {
                Layout.preferredWidth: 120
                Layout.preferredHeight: 35
                radius: 18
                color: isConnected ? "#4CAF50" : "#F44336"

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 8

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: "white"

                        SequentialAnimation on opacity {
                            running: isConnected
                            loops: Animation.Infinite
                            NumberAnimation { to: 0.3; duration: 1000 }
                            NumberAnimation { to: 1.0; duration: 1000 }
                        }
                    }

                    Label {
                        text: isConnected ? "Connected" : "Disconnected"
                        color: "white"
                        font.bold: true
                        font.pointSize: 9
                    }
                }
            }
        }
    }

    // ===== Main Content Area =====
    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: headerBar.height + 20
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        anchors.bottomMargin: 20
        spacing: 20

        // ===== Connection Settings =====
        GroupBox {
            Layout.fillWidth: true
            Layout.preferredHeight: 130
            background: Rectangle {
                radius: 12
                color: "#FFFFFF"
                border.color: "#1976D2"
                border.width: 2

                // Shadow effect
                Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: 4
                    anchors.leftMargin: 4
                    radius: 12
                    color: "#000000"
                    opacity: 0.1
                    z: -1
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 15

                // Tiêu đề
                Label {
                    text: "🔌 Connection Settings"
                    font.bold: true
                    font.pointSize: 14
                    color: "#1976D2"
                }

                // Controls trong một row
                RowLayout {
                    spacing: 20
                    Layout.fillWidth: true

                    // Protocol
                    ColumnLayout {
                        spacing: 4
                        Label {
                            text: "Protocol"
                            font.pointSize: 9
                            color: "#666"
                            font.bold: true
                        }
                        ComboBox {
                            id: protocolCombo
                            Layout.preferredWidth: 110
                            Layout.preferredHeight: 32
                            model: ["Serial", "TCP/IP", "HTTP"]
                            onCurrentTextChanged: {
                                selectedProtocol = currentText
                                portCombo.model = device.getAvailablePorts(selectedProtocol)
                            }
                        }
                    }

                    // Port
                    ColumnLayout {
                        spacing: 4
                        Label {
                            text: "Port"
                            font.pointSize: 9
                            color: "#666"
                            font.bold: true
                        }
                        ComboBox {
                            id: portCombo
                            Layout.preferredWidth: 110
                            Layout.preferredHeight: 32
                            model: device.getAvailablePorts(selectedProtocol)
                        }
                    }

                    // Baud Rate
                    ColumnLayout {
                        spacing: 4
                        Label {
                            text: "Baud Rate"
                            font.pointSize: 9
                            color: "#666"
                            font.bold: true
                            visible: selectedProtocol === "Serial"
                        }
                        ComboBox {
                            id: baudCombo
                            Layout.preferredWidth: 110
                            Layout.preferredHeight: 32
                            visible: selectedProtocol === "Serial"
                            model: ["1200","2400","4800","9600","19200","38400","57600","115200"]
                            currentIndex: 3
                        }
                    }

                    // Spacer
                    Item { Layout.fillWidth: true }

                    // Buttons
                    RowLayout {
                        spacing: 12

                        Button {
                            id: connectBtn
                            text: isConnected ? "🔓 Disconnect" : "🔌 Connect"
                            Layout.preferredWidth: 120
                            Layout.preferredHeight: 36
                            background: Rectangle {
                                radius: 8
                                color: isConnected ? "#2196F3" : "#5b9eba"
                                border.color: isConnected ? "#1565C0" : "#42A5F5"
                                border.width: 1
                            }
                            contentItem: Label {
                                text: connectBtn.text
                                anchors.centerIn: parent
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                color: "white"
                                font.bold: true
                                font.pointSize: 9
                            }
                            onClicked: {
                                if (isConnected) {
                                    device.disconnectFromDevice()
                                } else {
                                    var baud = selectedProtocol === "Serial" ? parseInt(baudCombo.currentText) : 0
                                    device.connectToDevice(selectedProtocol, portCombo.currentText, baud)
                                }
                            }
                        }

                        Button {
                            id: refreshBtn
                            text: "🔄 Refresh"
                            Layout.preferredWidth: 100
                            Layout.preferredHeight: 36
                            background: Rectangle {
                                radius: 8
                                color: "#4CAF50"
                                border.color: "#388E3C"
                                border.width: 1
                            }
                            contentItem: Label {
                                text: refreshBtn.text
                                anchors.centerIn: parent
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                color: "white"
                                font.bold: true
                                font.pointSize: 9
                            }
                            onClicked: portCombo.model = device.getAvailablePorts(selectedProtocol)
                        }
                    }
                }
            }
        }

        // ===== Row chứa Data Communication và LoRa Config =====
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 20

            // ===== Data Communication =====
            GroupBox {
                Layout.preferredWidth: 450
                Layout.fillHeight: true
                background: Rectangle {
                    radius: 12
                    color: "#FFFFFF"
                    border.color: "#388E3C"
                    border.width: 2

                    // Shadow effect
                    Rectangle {
                        anchors.fill: parent
                        anchors.topMargin: 4
                        anchors.leftMargin: 4
                        radius: 12
                        color: "#000000"
                        opacity: 0.1
                        z: -1
                    }
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    Label {
                        text: "📡 Data Communication"
                        font.bold: true
                        font.pointSize: 14
                        color: "#388E3C"
                    }

                    ScrollView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        ScrollBar.horizontal.policy: ScrollBar.AsNeeded
                        ScrollBar.vertical.policy: ScrollBar.AsNeeded

                        TextArea {
                            id: logArea
                            wrapMode: TextArea.Wrap
                            textFormat: TextEdit.PlainText
                            readOnly: true
                            selectByMouse: true
                            font.family: "Consolas, Monaco, 'Courier New', monospace"
                            font.pointSize: 10
                            color: "#1B5E20"
                            background: Rectangle {
                                color: "#F8F8F8"
                                border.color: "#E0E0E0"
                                border.width: 1
                                radius: 6
                            }
                            leftPadding: 10
                            rightPadding: 10
                            topPadding: 10
                            bottomPadding: 10
                            text: "=== LoRa Configuration Tool Started ===\n"
                            onTextChanged: cursorPosition = length
                        }
                    }

                    RowLayout {
                        spacing: 10

                        Button {
                            text: "🧹 Clear"
                            Layout.preferredHeight: 32
                            Layout.preferredWidth: 90
                            background: Rectangle {
                                radius: 6
                                color: parent.pressed ? "#FFB74D" : "#FFE0B2"
                                border.color: "#E65100"
                                border.width: 1
                            }
                            contentItem: Label {
                                text: parent.text
                                anchors.centerIn: parent
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                color: "#E65100"
                                font.bold: true
                                font.pointSize: 9
                            }
                            onClicked: logArea.text = "=== LoRa Configuration Tool Started ===\n"
                        }

                        Button {
                            text: "📋 Copy"
                            Layout.preferredHeight: 32
                            Layout.preferredWidth: 90
                            background: Rectangle {
                                radius: 6
                                color: parent.pressed ? "#81C784" : "#C8E6C9"
                                border.color: "#2E7D32"
                                border.width: 1
                            }
                            contentItem: Label {
                                text: parent.text
                                anchors.centerIn: parent
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                color: "#2E7D32"
                                font.bold: true
                                font.pointSize: 9
                            }
                            onClicked: {
                                logArea.selectAll()
                                logArea.copy()
                                logArea.deselect()
                            }
                        }

                        Item { Layout.fillWidth: true }
                    }
                }
            }

            // ===== LoRa Configuration =====
            GroupBox {
                Layout.fillWidth: true
                Layout.fillHeight: true
                background: Rectangle {
                    radius: 12
                    color: "#FFFFFF"
                    border.color: "#F57C00"
                    border.width: 2

                    // Shadow effect
                    Rectangle {
                        anchors.fill: parent
                        anchors.topMargin: 4
                        anchors.leftMargin: 4
                        radius: 12
                        color: "#000000"
                        opacity: 0.1
                        z: -1
                    }
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 15

                    Label {
                        text: "⚙️ LoRa Configuration"
                        font.bold: true
                        font.pointSize: 14
                        color: "#F57C00"
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 200
                        rowSpacing: 15

                        // Cột trái
                        ColumnLayout {
                            spacing: 12
                            Layout.leftMargin: 37
                            Repeater {
                                model: [
                                    {label: "Device ID", id: "devID", values: ["1","2","3","4","5","10","15","20"]},
                                    {label: "ADDH", id: "addh", values: ["0x00","0x01","0x02","0x03","0xFF"]},
                                    {label: "ADDL", id: "addl", values: ["0x00","0x01","0x02","0x03","0xFF"]},
                                    {label: "SPED", id: "sped", values: ["0x1A","0x1B","0x1C","0x2A","0x2B"]},
                                    {label: "CHAN", id: "chan", values: ["0","1","2","3","4","5","6","10","15","20","30"]}

                                ]

                                ColumnLayout {
                                    spacing: 4
                                    Label {
                                        text: modelData.label
                                        color: "#333"
                                        font.pointSize: 9
                                        font.bold: true
                                    }
                                    ComboBox {
                                        property string controlId: modelData.id
                                        editable: true
                                        Layout.preferredWidth: 140
                                        Layout.preferredHeight: 30
                                        model: modelData.values
                                        currentIndex: modelData.id === "baud232" ? 3 : 0
                                        Component.onCompleted: {
                                              root[modelData.id] = this
                                        }
                                    }
                                }
                            }
                        }

                        // Cột phải
                        ColumnLayout {
                            spacing: 12

                            Repeater {
                                model: [
                                    {label: "OPTION", id: "option", values: ["0x44","0x45","0x46","0x00","0xFF"]},
                                      {label: "232 Baud", id: "baud232", values: ["1200","2400","4800","9600","19200","38400","57600","115200"]},
                                    {label: "485 Baud", id: "baud485", values: ["1200","2400","4800","9600","19200","38400","57600","115200"]},
                                    {label: "232 Frame", id: "frame232", values: ["8N1","8E1","8O1","7N1","7E1","7O1"]},
                                    {label: "485 Frame", id: "frame485", values: ["8N1","8E1","8O1","7N1","7E1","7O1"]}
                                ]

                                ColumnLayout {
                                    spacing: 4
                                    Label {
                                        text: modelData.label
                                        color: "#333"
                                        font.pointSize: 9
                                        font.bold: true
                                    }
                                    ComboBox {
                                        property string controlId: modelData.id
                                        editable: true
                                        Layout.preferredWidth: 140
                                        Layout.preferredHeight: 30
                                        model: modelData.values
                                        currentIndex: modelData.id.includes("baud") ? 3 : 0
                                        Component.onCompleted: {
                                             root[modelData.id] = this
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Send Config Button
                    Button {
                        id: sendBtn
                        text: "⚡ Send Configuration"
                        enabled: isConnected
                        Layout.preferredWidth: 200
                        Layout.preferredHeight: 40
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: 15

                        background: Rectangle {
                            radius: 10
                            color: isConnected ? "#4CAF50" : "#C8E6C9"
                            border.color: isConnected ? "#388E3C" : "#A5D6A7"
                            border.width: 2
                        }

                        contentItem: Label {
                            text: sendBtn.text
                            anchors.centerIn: parent
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            color: isConnected ? "white" : "#666"
                            font.bold: true
                            font.pointSize: 11
                        }

                        onClicked: device.sendConfig(
                            root.devID ? (root.devID.editText || root.devID.currentText) : "",
                            root.addh ? (root.addh.editText || root.addh.currentText) : "",
                            root.addl ? (root.addl.editText || root.addl.currentText) : "",
                            root.sped ? (root.sped.editText || root.sped.currentText) : "",
                            root.chan ? (root.chan.editText || root.chan.currentText) : "",
                            root.option ? (root.option.editText || root.option.currentText) : "",
                            root.baud232 ? (root.baud232.editText || root.baud232.currentText) : "",
                            root.baud485 ? (root.baud485.editText || root.baud485.currentText) : "",
                            root.frame232 ? (root.frame232.editText || root.frame232.currentText) : "",
                            root.frame485 ? (root.frame485.editText || root.frame485.currentText) : ""
                        )

                    }
                }
            }
        }
    }



    // ===== Backend Connections =====
    Connections {
        target: device
        function onDataReceived(data) {
            var time = new Date().toLocaleTimeString()
            logArea.append("[" + time + "] " + data)
            logArea.cursorPosition = logArea.length
        }
        function onConnectionStatusChanged(connected) {
            isConnected = connected
            var time = new Date().toLocaleTimeString()
            logArea.append("[" + time + "] " + (connected ? "🟢 CONNECTED" : "🔴 DISCONNECTED"))
            logArea.cursorPosition = logArea.length
        }
        function onStatusReceived(success){
            if(success){
                logArea.append("✅ Device Config OK");
            }else{
                logArea.append("❌ Failed to Config");
            }
            logArea.cursorPosition = logArea.length
        }
    }

    Component.onCompleted: portCombo.model = device.getAvailablePorts(selectedProtocol)
}
