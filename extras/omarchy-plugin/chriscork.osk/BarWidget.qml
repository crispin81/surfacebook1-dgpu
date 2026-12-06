import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

// On-screen keyboard button (osk/surface-osk-toggle). Tap to show or hide
// the keyboard; scroll up or down on it to make the keyboard bigger or
// smaller. Highlighted while the keyboard is showing.
BarWidget {
  id: root
  moduleName: "chriscork.osk"

  property string oskState: "off"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰌌"
    active: root.oskState === "shown"
    tooltipText: root.oskState === "shown"
      ? "Hide the on-screen keyboard (scroll to resize)"
      : "Show the on-screen keyboard (scroll to resize)"
    horizontalMargin: 7.5
    onPressed: function(button) {
      // Show the new state straight away; the next read confirms it
      root.oskState = root.oskState === "shown" ? "hidden" : "shown"
      runner.command = ["surface-osk-toggle"]
      runner.running = true
    }
    onWheelMoved: function(delta) {
      if (runner.running) return
      runner.command = ["surface-osk-toggle", delta > 0 ? "bigger" : "smaller"]
      runner.running = true
    }
  }

  Process {
    id: runner
    onExited: reader.read()
  }

  Process {
    id: reader
    function read() { if (!running) running = true }
    command: ["surface-osk-toggle", "status"]
    stdout: StdioCollector {
      onStreamFinished: root.oskState = text.trim() || "off"
    }
  }
  Component.onCompleted: reader.read()
  // Picks up the keyboard popping up or hiding on its own
  Timer { interval: 2000; repeat: true; running: true; onTriggered: reader.read() }
}
