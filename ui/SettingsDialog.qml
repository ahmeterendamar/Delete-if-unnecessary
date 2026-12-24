import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: settingsDialog
    modal: true
    anchors.centerIn: Overlay.overlay
    width: 380
    padding: 0
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    property bool isTurkish: false
    signal settingsUpdated()

    background: Rectangle {
        color: "#15181E"
        border.color: "#2A2F3A"
        border.width: 1
        radius: 10
    }

    // Reusable dark studio checkbox
    component StudioCheckBox: CheckBox {
        id: control
        spacing: 8
        indicator: Rectangle {
            implicitWidth: 16
            implicitHeight: 16
            x: control.leftPadding
            y: parent.height / 2 - height / 2
            radius: 4
            color: control.checked ? "#FF6B2B" : "#1A1E26"
            border.color: control.checked ? "#FF6B2B" : (control.hovered ? "#4A5264" : "#2E3440")
            border.width: 1

            Text {
                anchors.centerIn: parent
                text: "✓"
                color: "#0E1013"
                font.pixelSize: 11
                font.bold: true
                visible: control.checked
            }
        }
        contentItem: Text {
            text: control.text
            color: control.hovered ? "#F0F2F5" : "#C8CDD6"
            font.pixelSize: 12
            leftPadding: control.indicator.width + control.spacing
            verticalAlignment: Text.AlignVCenter
        }
    }

    contentItem: ColumnLayout {
        spacing: 14

        // Dialog header
        Rectangle {
            Layout.fillWidth: true
            height: 46
            color: "#1A1E26"
            radius: 10

            // Square off bottom corners
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 10
                color: "#1A1E26"
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 12

                Text {
                    text: settingsDialog.isTurkish ? "Ayarlar" : "Settings"
                    color: "#F0F2F5"
                    font.pixelSize: 15
                    font.bold: true
                }

                Item { Layout.fillWidth: true }

                Button {
                    text: "✕"
                    onClicked: settingsDialog.close()
                    background: Rectangle {
                        color: parent.hovered ? "#2A2F3A" : "transparent"
                        radius: 6
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "#8B929E"
                        font.pixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        padding: 4
                    }
                }
            }
        }

        // Body content
        ColumnLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 16
            Layout.rightMargin: 16
            Layout.bottomMargin: 16
            spacing: 10

            Text {
                text: settingsDialog.isTurkish ? "TEMİZLEME KURALLARI" : "CLEANING RULES"
                color: "#7C8391"
                font.pixelSize: 11
                font.bold: true
            }

            StudioCheckBox {
                text: settingsDialog.isTurkish ? "Tek satırlı yorumları sil (//, #)" : "Remove single-line comments (//, #)"
                checked: bridge.removeSingleLine
                onToggled: {
                    bridge.removeSingleLine = checked
                    settingsDialog.settingsUpdated()
                }
            }

            StudioCheckBox {
                text: settingsDialog.isTurkish ? "Çok satırlı blokları sil (/* ... */)" : "Remove block comments (/* ... */)"
                checked: bridge.removeMultiLine
                onToggled: {
                    bridge.removeMultiLine = checked
                    settingsDialog.settingsUpdated()
                }
            }

            StudioCheckBox {
                text: settingsDialog.isTurkish ? "TODO / FIXME notlarını koru" : "Keep TODO / FIXME notes"
                checked: bridge.keepTodo
                onToggled: {
                    bridge.keepTodo = checked
                    settingsDialog.settingsUpdated()
                }
            }

            StudioCheckBox {
                text: settingsDialog.isTurkish ? "Dokümantasyon notlarını koru (///)" : "Keep /// documentation comments"
                checked: bridge.keepDocs
                onToggled: {
                    bridge.keepDocs = checked
                    settingsDialog.settingsUpdated()
                }
            }

            StudioCheckBox {
                text: settingsDialog.isTurkish ? "Gereksiz boş satırları toparla" : "Collapse empty lines"
                checked: bridge.collapseBlankLines
                onToggled: {
                    bridge.collapseBlankLines = checked
                    settingsDialog.settingsUpdated()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#252932"
                Layout.topMargin: 4
                Layout.bottomMargin: 4
            }

            Text {
                text: settingsDialog.isTurkish ? "UYGULAMA" : "APPLICATION"
                color: "#7C8391"
                font.pixelSize: 11
                font.bold: true
            }

            StudioCheckBox {
                text: settingsDialog.isTurkish ? "Windows ile otomatik başlat" : "Start with Windows"
                checked: bridge.startWithWindows
                onToggled: {
                    bridge.startWithWindows = checked
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#252932"
                Layout.topMargin: 4
                Layout.bottomMargin: 4
            }

            Text {
                text: settingsDialog.isTurkish ? "DİL / LANGUAGE" : "LANGUAGE / DİL"
                color: "#7C8391"
                font.pixelSize: 11
                font.bold: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Button {
                    Layout.fillWidth: true
                    text: "English"
                    onClicked: bridge.language = "en"
                    background: Rectangle {
                        color: !settingsDialog.isTurkish ? "#FF6B2B" : (parent.hovered ? "#232832" : "#1A1E26")
                        border.color: !settingsDialog.isTurkish ? "#FF6B2B" : "#2A2F3A"
                        radius: 6
                    }
                    contentItem: Text {
                        text: parent.text
                        color: !settingsDialog.isTurkish ? "#0E1013" : "#C8CDD6"
                        font.pixelSize: 12
                        font.bold: !settingsDialog.isTurkish
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        padding: 7
                    }
                }

                Button {
                    Layout.fillWidth: true
                    text: "Turkish"
                    onClicked: bridge.language = "tr"
                    background: Rectangle {
                        color: settingsDialog.isTurkish ? "#FF6B2B" : (parent.hovered ? "#232832" : "#1A1E26")
                        border.color: settingsDialog.isTurkish ? "#FF6B2B" : "#2A2F3A"
                        radius: 6
                    }
                    contentItem: Text {
                        text: parent.text
                        color: settingsDialog.isTurkish ? "#0E1013" : "#C8CDD6"
                        font.pixelSize: 12
                        font.bold: settingsDialog.isTurkish
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        padding: 7
                    }
                }
            }

            // Done button
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 8

                Item { Layout.fillWidth: true }

                Button {
                    text: settingsDialog.isTurkish ? "Tamam" : "Done"
                    onClicked: settingsDialog.close()
                    background: Rectangle {
                        color: parent.hovered ? "#FF8247" : "#FF6B2B"
                        radius: 6
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "#0E1013"
                        font.pixelSize: 12
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 20
                        rightPadding: 20
                        topPadding: 7
                        bottomPadding: 7
                    }
                }
            }
        }
    }
}