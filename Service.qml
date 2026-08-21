import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.Commons

Item {
  id: root

  readonly property int revealThickness: 1

  property var shell: null
  property var barHoverObservers: []
  property bool barSurfaceHovered: false
  property bool edgeHovered: false
  
  readonly property var bar: shell ? shell.bar : null
  readonly property string position: bar ? bar.position : "top"
  readonly property bool vertical: position === "left" || position === "right"
  readonly property bool barHidden: bar ? bar.barHidden : true
  readonly property bool centerSectionHovered: bar && "centerSectionHovered" in bar
    ? bar.centerSectionHovered : false
  readonly property bool barHovered: barSurfaceHovered || centerSectionHovered
  readonly property bool popoutOpen: bar && bar.activePopout !== null

  function refreshBarSurfaceHovered() {
    for (const observer of barHoverObservers) {
      if (observer && observer.hovered) {
        barSurfaceHovered = true
        return
      }
    }
    barSurfaceHovered = false
  }

  function removeBarHoverObserver(observer) {
    barHoverObservers = barHoverObservers.filter(candidate => candidate !== observer)
    refreshBarSurfaceHovered()
  }

  function observeBarPanels() {
    if (!bar || !("data" in bar)) return

    const observedWindows = barHoverObservers.map(observer => observer.observedWindow)
    for (let i = 0; i < bar.data.length; ++i) {
      const variants = bar.data[i]
      if (!variants || !("instances" in variants)) continue

      for (let j = 0; j < variants.instances.length; ++j) {
        const window = variants.instances[j]
        if (!window || !("contentItem" in window) || !("screen" in window)
            || "ghostScreen" in window || observedWindows.includes(window)) continue

        const observer = barHoverObserverComponent.createObject(window.contentItem, {
          "observedWindow": window
        })
        if (observer) {
          barHoverObservers = barHoverObservers.concat([observer])
          observedWindows.push(window)
        }
      }
    }
  }

  Component.onCompleted: {
    Qt.callLater(root.observeBarPanels)
    if (bar) {
      bar.barHidden = true
      if ("exclusionMode" in root.bar) {
        root.bar.exclusionMode = ExclusionMode.Ignore
      }
      if ("WlrLayershell" in root.bar) {
        root.bar.WlrLayershell.exclusiveZone = 0
      }
      Qt.callLater(observeBarPanels)
    }
  }

  Component {
    id: barHoverObserverComponent

    Item {
      required property var observedWindow
      readonly property alias hovered: wholeBarHover.hovered

      anchors.fill: parent
      z: 1000000

      HoverHandler {
        id: wholeBarHover
        blocking: false
        onHoveredChanged: root.refreshBarSurfaceHovered()
      }

      Component.onDestruction: root.removeBarHoverObserver(this)
    }
  }

  // Main visibility control - check state continuously
  Timer {
    interval: 50  // Check frequently for hover state changes
    running: true
    repeat: true
    
    onTriggered: {
      if (!root.bar) return
      
      // Show bar if hovering edge, bar, or popout open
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
        implicitWidth: root.vertical ? root.revealThickness : 0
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
    function onScreensChanged() { Qt.callLater(root.observeBarPanels) }
  }

  onBarChanged: Qt.callLater(root.observeBarPanels)
}
