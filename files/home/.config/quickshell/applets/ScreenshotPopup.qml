import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../components"
import "../services"

// Screenshot action popup: preview + Copy / Save / Delete.
// Triggered from screenshot.sh via: qs ipc call shot popup <file>
Scope {
    id: root

    property bool active: false
    property string path: ""

    signal requestClose()

    function dismiss() {
        auto.stop();
        if (root.active) root.requestClose();
    }

    function copy() {
        Quickshell.execDetached(["sh", "-c", "wl-copy --type image/png < \"$1\"", "sh", root.path]);
        root.dismiss();
    }

    function save() {
        // the file is already written to ~/Pictures/Screenshots
        root.dismiss();
    }

    function remove() {
        Quickshell.execDetached(["rm", "-f", root.path]);
        root.dismiss();
    }

    IpcHandler {
        target: "shot"
        function popup(p: string): void {
            root.path = p;
            // recreate the window so the entrance animation replays
            root.active = false;
            Qt.callLater(() => { root.active = true; });
            auto.restart();
        }
    }

    Timer {
        id: auto
        interval: 12000
        onTriggered: root.dismiss()
    }

    Variants {
        model: Quickshell.screens

        LazyLoader {
            required property var modelData
            active: root.active

            PanelWindow {
                id: win
                screen: modelData
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                anchors { top: true; bottom: true; left: true; right: true }

                // Click anywhere outside the card to dismiss (must sit below the card)
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.dismiss()
                }

                // Card
                Rectangle {
                    id: card
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 40
                    width: 440
                    height: col.implicitHeight + 32
                    radius: Theme.rCard
                    color: Theme.surface_container
                    border.color: Theme.line
                    border.width: 1.5

                    // Entrance — same feel as Bruteon notification toasts
                    opacity: 0
                    scale: 0.92
                    transform: Translate { id: slide }
                    Component.onCompleted: entrance.start()
                    ParallelAnimation {
                        id: entrance
                        NumberAnimation { target: slide; property: "x"; from: 80; to: 0; duration: Theme.durMed; easing.type: Easing.OutCubic }
                        NumberAnimation { target: card; property: "opacity"; from: 0.0; to: 1.0; duration: Theme.durFast; easing.type: Easing.OutCubic }
                        NumberAnimation { target: card; property: "scale"; from: 0.92; to: 1.0; duration: Theme.durMed; easing.type: Easing.OutBack; easing.overshoot: 1.12 }
                    }

                    // Exit — mirror of the entrance
                    ParallelAnimation {
                        id: leaving
                        onFinished: root.active = false
                        NumberAnimation { target: slide; property: "x"; to: 80; duration: Theme.durFast; easing.type: Easing.InCubic }
                        NumberAnimation { target: card; property: "opacity"; to: 0.0; duration: Theme.durFast; easing.type: Easing.InCubic }
                        NumberAnimation { target: card; property: "scale"; to: 0.92; duration: Theme.durFast; easing.type: Easing.InCubic }
                    }

                    Connections {
                        target: root
                        function onRequestClose() { if (!leaving.running) leaving.start(); }
                    }

                    ColumnLayout {
                        id: col
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        // Header
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: "󰕏"
                                font.family: Theme.font
                                font.pixelSize: Theme.fsBody
                                color: Theme.primary
                            }
                            Text {
                                text: "Screenshot"
                                font.family: Theme.fontBold
                                font.weight: Font.Bold
                                font.pixelSize: Theme.fsBody
                                color: Theme.on_surface
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: root.path.slice(root.path.lastIndexOf("/") + 1)
                                font.family: Theme.font
                                font.pixelSize: Theme.fsCaption
                                color: Theme.on_surface_variant
                                elide: Text.ElideMiddle
                                Layout.maximumWidth: 200
                            }
                        }

                        // Preview
                        Rectangle {
                            Layout.fillWidth: true
                            height: 200
                            radius: Theme.rChip
                            color: Theme.surface
                            border.color: Theme.line
                            border.width: 1

                            Image {
                                anchors.fill: parent
                                anchors.margins: 4
                                source: root.path.startsWith("file:") ? root.path : "file://" + root.path
                                fillMode: Image.PreserveAspectFit
                                asynchronous: true
                                sourceSize.width: 880
                                sourceSize.height: 440
                            }
                        }

                        // Actions
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            KeycapButton {
                                Layout.fillWidth: true
                                height: 34
                                icon: "󰆏"
                                text: "Copy"
                                iconSize: 13
                                textSize: Theme.fsCaption
                                hoverColor: Theme.primary_container
                                onClicked: root.copy()
                            }
                            KeycapButton {
                                Layout.fillWidth: true
                                height: 34
                                icon: "󰝤"
                                text: "Save"
                                iconSize: 13
                                textSize: Theme.fsCaption
                                hoverColor: Theme.mint
                                onClicked: root.save()
                            }
                            KeycapButton {
                                Layout.fillWidth: true
                                height: 34
                                icon: "󰍴"
                                text: "Delete"
                                iconSize: 13
                                textSize: Theme.fsCaption
                                hoverColor: Theme.rose
                                onClicked: root.remove()
                            }
                        }
                    }
                }
            }
        }
    }
}
