import Quickshell
import Quickshell.Wayland
import QtQuick

Item {
    id: root

    property var shell: null
        readonly property var bar: shell ? shell.bar : null

            Variants {
                model: Quickshell.screens

                delegate: Component {
                    PanelWindow {
                        required property var modelData

                        screen: modelData

                        color: "transparent"
                        exclusionMode: ExclusionMode.Ignore

                        implicitWidth: 0
                        implicitHeight: 30

                        anchors {
                            top: true
                            left: true
                            right: true
                        }

                        WlrLayershell.namespace: "bar-autohide"
                        WlrLayershell.layer: WlrLayer.Top
                        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

                        HoverHandler {
                            onHoveredChanged: {
                                if (!root.bar)
                                    return

                                root.bar.barHidden = hovered ? false : true
                            }
                        }
                    }
                }
            }

            Component.onCompleted: {
                if (bar)
                    bar.barHidden = true
            }
        }