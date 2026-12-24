import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: root
    width: 720
    height: 500
    minimumWidth: 560
    minimumHeight: 400
    visible: true
    title: "Delete if unnecessary"
    color: "#0E1013"

    property bool isTurkish: bridge.language === "tr"

    // Position compact window near bottom-right corner on launch
    Component.onCompleted: {
        x = Screen.width - width - 36
        y = Screen.height - height - 80
    }

    // Hide to system tray instead of quitting when closed
    onClosing: (close) => {
        close.accepted = false
        root.hide()
    }

    function runClean() {
        outputArea.text = bridge.processCode(inputArea.text)
    }

    function countLines(text) {
        if (!text || text.length === 0) return 0
        return text.split("\n").length
    }

    // Separate settings dialog component
    SettingsDialog {
        id: settingsDialog
        isTurkish: root.isTurkish
        onSettingsUpdated: root.runClean()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        // Header bar
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Image {
                source: "../assets/logo.png"
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                Layout.maximumWidth: 26
                Layout.maximumHeight: 26
                fillMode: Image.PreserveAspectFit
                mipmap: true
            }

            ColumnLayout {
                spacing: 1
                Text {
                    text: "Delete if unnecessary"
                    color: "#F0F2F5"
                    font.pixelSize: 16
                    font.bold: true
                }
                Text {
                    text: root.isTurkish
                        ? "Gereksiz yorum satırlarını tek tıkla güvenle temizle"
                        : "Strip unnecessary comments safely in one click"
                    color: "#7C8391"
                    font.pixelSize: 11
                }
            }

            Item { Layout.fillWidth: true }

            // Open Settings Dialog button
            Button {
                text: root.isTurkish ? "Ayarlar" : "Settings"
                onClicked: settingsDialog.open()
                background: Rectangle {
                    color: parent.hovered ? "#232832" : "#15181E"
                    border.color: parent.hovered ? "#FF6B2B" : "#2A2F3A"
                    radius: 6
                }
                contentItem: Text {
                    text: parent.text
                    color: parent.hovered ? "#FF6B2B" : "#C8CDD6"
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 12
                    rightPadding: 12
                    topPadding: 6
                    bottomPadding: 6
                }
            }

            // Fullscreen toggle
            Button {
                text: root.visibility === Window.FullScreen
                    ? (root.isTurkish ? "Küçült" : "Exit")
                    : (root.isTurkish ? "Tam Ekran" : "Fullscreen")
                onClicked: {
                    root.visibility = root.visibility === Window.FullScreen
                        ? Window.Windowed
                        : Window.FullScreen
                }
                background: Rectangle {
                    color: parent.hovered ? "#232832" : "#15181E"
                    border.color: "#2A2F3A"
                    radius: 6
                }
                contentItem: Text {
                    text: parent.text
                    color: "#C8CDD6"
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 10
                    rightPadding: 10
                    topPadding: 6
                    bottomPadding: 6
                }
            }
        }

        // Code editors side by side
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            // Input panel
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: root.isTurkish ? "GİRİŞ KODU" : "INPUT"
                        color: "#8B929E"
                        font.pixelSize: 11
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: root.countLines(inputArea.text) + (root.isTurkish ? " satır" : " lines")
                        color: "#5C6370"
                        font.pixelSize: 11
                    }
                }

                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    TextArea {
                        id: inputArea
                        color: "#E4E7EC"
                        font.family: "Consolas"
                        font.pixelSize: 13
                        placeholderText: root.isTurkish ? "Kodunu buraya yapıştır..." : "Paste your code here..."
                        placeholderTextColor: "#4E5460"
                        selectByMouse: true
                        wrapMode: TextArea.NoWrap
                        Component.onCompleted: bridge.attachHighlighter(textDocument)
                        onTextChanged: root.runClean()
                        background: Rectangle {
                            color: "#15181E"
                            border.color: inputArea.activeFocus ? "#FF6B2B" : "#252932"
                            radius: 8
                        }
                    }
                }
            }

            // Output panel
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: root.isTurkish ? "TEMİZLENMİŞ KOD" : "CLEANED OUTPUT"
                        color: "#8B929E"
                        font.pixelSize: 11
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        property int diff: Math.max(0, root.countLines(inputArea.text) - root.countLines(outputArea.text))
                        text: root.countLines(outputArea.text) + (root.isTurkish ? " satır" : " lines") + (diff > 0 ? "  (-" + diff + ")" : "")
                        color: diff > 0 ? "#FF6B2B" : "#5C6370"
                        font.pixelSize: 11
                    }
                }

                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    TextArea {
                        id: outputArea
                        color: "#E4E7EC"
                        font.family: "Consolas"
                        font.pixelSize: 13
                        readOnly: true
                        selectByMouse: true
                        wrapMode: TextArea.NoWrap
                        placeholderText: root.isTurkish ? "Temizlenmiş kod burada görünür..." : "Cleaned code appears here..."
                        placeholderTextColor: "#4E5460"
                        Component.onCompleted: bridge.attachHighlighter(textDocument)
                        background: Rectangle {
                            color: "#15181E"
                            border.color: "#252932"
                            radius: 8
                        }
                    }
                }
            }
        }

        // Bottom action bar
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Button {
                text: root.isTurkish ? "Yapıştır" : "Paste"
                onClicked: {
                    inputArea.selectAll()
                    inputArea.paste()
                }
                background: Rectangle {
                    color: parent.hovered ? "#232832" : "#15181E"
                    border.color: "#2A2F3A"
                    radius: 6
                }
                contentItem: Text {
                    text: parent.text
                    color: "#C8CDD6"
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 14
                    rightPadding: 14
                    topPadding: 8
                    bottomPadding: 8
                }
            }

            Button {
                text: root.isTurkish ? "Temizle" : "Clear"
                onClicked: {
                    inputArea.text = ""
                    outputArea.text = ""
                }
                background: Rectangle {
                    color: parent.hovered ? "#232832" : "#15181E"
                    border.color: "#2A2F3A"
                    radius: 6
                }
                contentItem: Text {
                    text: parent.text
                    color: "#C8CDD6"
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 14
                    rightPadding: 14
                    topPadding: 8
                    bottomPadding: 8
                }
            }

            Item { Layout.fillWidth: true }

            Button {
                id: copyBtn
                property bool copied: false
                text: copied
                    ? (root.isTurkish ? "Kopyalandı!" : "Copied!")
                    : (root.isTurkish ? "Temiz Kodu Kopyala" : "Copy Cleaned Code")
                enabled: outputArea.text.length > 0
                opacity: enabled ? 1.0 : 0.45
                onClicked: {
                    bridge.copyToClipboard(outputArea.text)
                    copyBtn.copied = true
                    copyTimer.restart()
                }
                background: Rectangle {
                    color: parent.hovered && parent.enabled ? "#FF8247" : "#FF6B2B"
                    radius: 6
                }
                contentItem: Text {
                    text: parent.text
                    color: "#0E1013"
                    font.pixelSize: 13
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 18
                    rightPadding: 18
                    topPadding: 8
                    bottomPadding: 8
                }
            }

            Timer {
                id: copyTimer
                interval: 1200
                onTriggered: copyBtn.copied = false
            }
        }
    }
}