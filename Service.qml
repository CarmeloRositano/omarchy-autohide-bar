import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.Commons

Item {
  id: root

  readonly property int revealThickness: 1

  property var shell: null
  property bool edgeHovered: false
  
  readonly property var bar: shell ? shell.bar : null
  readonly property string position: bar ? bar.position : "top"
  readonly property bool vertical: position === "left" || position === "right"
  readonly property bool barHidden: bar ? bar.barHidden : true
  readonly property bool popoutOpen: bar && bar.activePopout !== null
  readonly property bool barHovered: bar && "barHovered" in bar ? bar.barHovered : false

  Component.onCompleted: {
    if (bar) {
      bar.barHidden = true
      if ("exclusionMode" in bar) {
        bar.exclusionMode = ExclusionMode.Ignore
      }
      if ("WlrLayershell" in bar) {
        bar.WlrLayershell.exclusiveZone = 0
      }
    }
  }

  // Main visibility control
  Timer {
    interval: 50
    running: true
    repeat: true
    
    onTriggered: {
      if (!root.bar) return
      
      if (root.edgeHovered || root.barHovered || root.popoutOpen) {
        root.bar.barHidden = false
      } else {
        root.bar.barHidden = true
      }
    }
  }

  Variants {
    model: Quickshell.screens

    delegate: Component {
      PanelWindow {
        required property var modelData

        screen: modelData
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        // If the bar is on the sides
        implicitWidth: root.vertical ? root.revealThickness : 0
        // If the bar is on the top or bottom
        implicitHeight: root.vertical ? 0 : root.revealThickness

        anchors {
          top: root.position === "top" || root.vertical
          bottom: root.position === "bottom" || root.vertical
          left: root.position === "left" || !root.vertical
          right: root.position === "right" || !root.vertical
        }

        WlrLayershell.namespace: "bar-autohide-trigger"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        HoverHandler {
          onHoveredChanged: {
            root.edgeHovered = hovered
          }
        }
      }
    }
  }

  Connections {
    target: Quickshell
    function onScreensChanged() { }
  }
}
