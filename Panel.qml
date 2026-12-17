import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Panel {
  id: root
  moduleName: "madmasx.looknfeel"
  ipcTarget: "madmasx.looknfeel"

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  // Safe theme helpers (matching madmasx.docker)
  readonly property color fg: root.bar ? root.bar.foreground : "#ffffff"
  readonly property color bg: root.bar ? root.bar.background : "#000000"
  readonly property color urgentColor: root.bar ? root.bar.urgent : "#ff5555"
  readonly property color accentColor: Commons.Color.accent || "#8d8d8d"
  readonly property string fontFam: root.bar ? root.bar.fontFamily : Style.font.family
  readonly property color hoverFill: root.bar ? Style.hoverFillFor(root.bar.foreground, root.accentColor) : "transparent"
  readonly property color selectedFill: root.bar ? Style.selectedFillFor(root.bar.foreground, root.accentColor) : "transparent"

  // Active tab: "display" | "blur" | "borders" | "opacity"
  property string activeTab: "display"

  // Live Hyprland visual properties
  property int borderSize: Number(setting("borderSize", 1))
  property int rounding: Number(setting("rounding", 6))
  property int gapsIn: Number(setting("gapsIn", 4))
  property int gapsOut: Number(setting("gapsOut", 9))
  property real activeOpacity: Number(setting("activeOpacity", 1.0))
  property real inactiveOpacity: Number(setting("inactiveOpacity", 0.94))
  property bool dimInactive: setting("dimInactive", false) === true
  property bool blurEnabled: setting("blurEnabled", true) === true
  property int blurSize: Number(setting("blurSize", 5))
  property int blurPasses: Number(setting("blurPasses", 3))
  property real blurNoise: Number(setting("blurNoise", 0.01))
  property real blurContrast: Number(setting("blurContrast", 0.89))
  property real blurBrightness: Number(setting("blurBrightness", 1.0))
  property real blurVibrancy: Number(setting("blurVibrancy", 0.17))
  property bool blurPopups: false
  property bool blurXray: false
  property bool shadowEnabled: false
  property bool autoApply: true

  // Display properties (brightness, gamma, blue light, animations)
  property int screenBrightness: 50
  property int screenGamma: 100
  property bool nightLightOn: false
  property int colorTemp: 4000
  property bool animationsEnabled: true
  property real columnWidth: 0.50
  property bool terminalOnly: true
  property int menuBorder: 2

  property bool startupDone: false
  property bool applyPending: false
  property string statusError: ""

  readonly property string helperPath: {
    var url = String(Qt.resolvedUrl("bin/looknfeel-ctl"))
    return url.indexOf("file://") === 0 ? url.substring(7) : url
  }

  function clamp(val, lo, hi) {
    return Math.max(lo, Math.min(hi, val))
  }

  function round2(val) {
    return Math.round(val * 100) / 100
  }

  function safeInt(val, fallback) {
    var n = parseInt(val, 10)
    return isNaN(n) ? fallback : n
  }

  function safeFloat(val, fallback) {
    var n = parseFloat(String(val).replace(",", "."))
    return isNaN(n) ? fallback : n
  }

  function loadFromSettings() {
    autoApply = setting("autoApply", true) !== false
    borderSize = safeInt(setting("borderSize", 1), 1)
    rounding = safeInt(setting("rounding", 6), 6)
    gapsIn = safeInt(setting("gapsIn", 4), 4)
    gapsOut = safeInt(setting("gapsOut", 9), 9)
    activeOpacity = safeFloat(setting("activeOpacity", 1.0), 1.0)
    inactiveOpacity = safeFloat(setting("inactiveOpacity", 0.94), 0.94)
    dimInactive = setting("dimInactive", false) === true
    blurEnabled = setting("blurEnabled", true) !== false
    blurSize = safeInt(setting("blurSize", 5), 5)
    blurPasses = safeInt(setting("blurPasses", 3), 3)
    blurNoise = safeFloat(setting("blurNoise", 0.01), 0.01)
    blurContrast = safeFloat(setting("blurContrast", 0.89), 0.89)
    blurBrightness = safeFloat(setting("blurBrightness", 1.0), 1.0)
    blurVibrancy = safeFloat(setting("blurVibrancy", 0.17), 0.17)
    blurPopups = setting("blurPopups", false) === true
    blurXray = setting("blurXray", false) === true
    shadowEnabled = setting("shadowEnabled", false) === true
    animationsEnabled = setting("animationsEnabled", true) !== false
    columnWidth = safeFloat(setting("columnWidth", 0.50), 0.50)
    if (setting("screenBrightness", -1) >= 0) screenBrightness = safeInt(setting("screenBrightness", 50), 50)
    if (setting("screenGamma", -1) >= 0) screenGamma = safeInt(setting("screenGamma", 100), 100)
    if (setting("nightLightOn", null) !== null) nightLightOn = setting("nightLightOn", false) === true
    if (setting("colorTemp", -1) >= 0) colorTemp = safeInt(setting("colorTemp", 4000), 4000)
  }

  function persistSettings() {
    var next = Object.assign({}, root.settings, {
      autoApply: root.autoApply,
      borderSize: root.borderSize,
      rounding: root.rounding,
      gapsIn: root.gapsIn,
      gapsOut: root.gapsOut,
      activeOpacity: root.round2(root.activeOpacity),
      inactiveOpacity: root.round2(root.inactiveOpacity),
      dimInactive: root.dimInactive,
      blurEnabled: root.blurEnabled,
      blurSize: root.blurSize,
      blurPasses: root.blurPasses,
      blurNoise: root.round2(root.blurNoise),
      blurContrast: root.round2(root.blurContrast),
      blurBrightness: root.round2(root.blurBrightness),
      blurVibrancy: root.round2(root.blurVibrancy),
      blurPopups: root.blurPopups,
      blurXray: root.blurXray,
      shadowEnabled: root.shadowEnabled,
      animationsEnabled: root.animationsEnabled,
      columnWidth: root.round2(root.columnWidth),
      screenBrightness: root.screenBrightness,
      screenGamma: root.screenGamma,
      nightLightOn: root.nightLightOn,
      colorTemp: root.colorTemp
    })
    root.settings = next
    if (root.bar && root.bar.shell) {
      root.bar.shell.updateEntryInline(root.moduleName, next)
    }
  }

  function scheduleApply() { applyDebounce.restart() }
  function scheduleBrightness() { brightnessDebounce.restart() }
  function scheduleGamma() { gammaDebounce.restart() }
  function scheduleNightLight() { nightDebounce.restart() }
  function scheduleColumnWidth() { colWidthDebounce.restart() }
  function scheduleMenuBorder() { menuBorderDebounce.restart() }

  function applyNow() {
    statusError = ""
    applyProc.command = [
      root.helperPath, "apply",
      String(root.borderSize),
      String(root.rounding),
      String(root.gapsIn),
      String(root.gapsOut),
      root.round2(root.activeOpacity).toFixed(2),
      root.round2(root.inactiveOpacity).toFixed(2),
      root.dimInactive ? "1" : "0",
      root.blurEnabled ? "1" : "0",
      String(root.blurSize),
      String(root.blurPasses),
      root.blurXray ? "1" : "0",
      root.shadowEnabled ? "1" : "0",
      root.round2(root.blurNoise).toFixed(2),
      root.round2(root.blurContrast).toFixed(2),
      root.round2(root.blurBrightness).toFixed(2),
      root.round2(root.blurVibrancy).toFixed(2),
      root.blurPopups ? "1" : "0",
      root.animationsEnabled ? "1" : "0",
      root.round2(root.columnWidth).toFixed(2),
      root.terminalOnly ? "1" : "0"
    ]
    if (applyProc.running) {
      applyPending = true
    } else {
      applyProc.running = true
    }
  }

  function applyBrightness() {
    Quickshell.execDetached([root.helperPath, "brightness", String(root.screenBrightness)])
  }

  function applyGamma() {
    Quickshell.execDetached([root.helperPath, "gamma", String(root.screenGamma)])
  }

  function applyNightLight() {
    Quickshell.execDetached([root.helperPath, "nightlight", root.nightLightOn ? "1" : "0", String(root.colorTemp)])
  }

  function applyAnimations() {
    Quickshell.execDetached([root.helperPath, "animations", root.animationsEnabled ? "1" : "0"])
  }

  function applyColumnWidth() {
    Quickshell.execDetached([root.helperPath, "column-width", root.round2(root.columnWidth).toFixed(2)])
  }

  function applyMenuBorder() {
    Quickshell.execDetached([root.helperPath, "menu-border", String(root.menuBorder)])
  }

  function applyStartupState() {
    if (root.startupDone) return
    root.startupDone = true
    if (!restoreProc.running) restoreProc.running = true
  }

  function applyTsv(text) {
    var f = String(text || "").trim().split("\t")
    if (f.length >= 17) {
      root.borderSize = root.safeInt(f[0], 1)
      root.rounding = root.safeInt(f[1], 6)
      root.gapsIn = root.safeInt(f[2], 4)
      root.gapsOut = root.safeInt(f[3], 9)
      root.activeOpacity = root.safeFloat(f[4], 1.0)
      root.inactiveOpacity = root.safeFloat(f[5], 0.94)
      root.dimInactive = f[6] === "1"
      root.blurEnabled = f[7] === "1"
      root.blurSize = root.safeInt(f[8], 5)
      root.blurPasses = root.safeInt(f[9], 3)
      root.blurXray = f[10] === "1"
      root.shadowEnabled = f[11] === "1"
      root.blurNoise = root.safeFloat(f[12], 0.01)
      root.blurContrast = root.safeFloat(f[13], 0.89)
      root.blurBrightness = root.safeFloat(f[14], 1.0)
      root.blurVibrancy = root.safeFloat(f[15], 0.17)
      root.blurPopups = f[16] === "1"
    }
    if (f.length >= 22) {
      root.screenBrightness = root.safeInt(f[17], 50)
      root.screenGamma = root.safeInt(f[18], 100)
      root.nightLightOn = f[19] === "1"
      root.colorTemp = root.safeInt(f[20], 4000)
      root.animationsEnabled = f[21] === "1"
    }
    if (f.length >= 23) {
      root.columnWidth = root.safeFloat(f[22], 0.50)
    }
    if (f.length >= 24) {
      root.autoApply = f[23] === "1"
    }
    if (f.length >= 25) {
      root.terminalOnly = f[24] === "1"
    }
    if (f.length >= 26) {
      root.menuBorder = root.safeInt(f[25], 2)
    }
  }

  function setTempPreset(kelvin) {
    root.colorTemp = kelvin
    root.nightLightOn = kelvin < 6500
    applyNightLight()
  }

  function readLive() {
    if (!readProc.running) readProc.running = true
  }

  function applyPreset(name) {
    if (name === "minimal") {
      borderSize = 1; rounding = 6; gapsIn = 4; gapsOut = 8
      activeOpacity = 0.96; inactiveOpacity = 0.90; dimInactive = false
      blurEnabled = true; blurSize = 5; blurPasses = 3; blurNoise = 0.01
      blurContrast = 0.90; blurBrightness = 1.00; blurVibrancy = 0.16
      blurPopups = false; blurXray = false; shadowEnabled = false
    } else if (name === "glass") {
      borderSize = 1; rounding = 10; gapsIn = 4; gapsOut = 8
      activeOpacity = 0.78; inactiveOpacity = 0.72; dimInactive = false
      blurEnabled = true; blurSize = 20; blurPasses = 6; blurNoise = 0.03
      blurContrast = 1.15; blurBrightness = 1.08; blurVibrancy = 0.60
      blurPopups = true; blurXray = false; shadowEnabled = true
    } else if (name === "zen") {
      borderSize = 1; rounding = 0; gapsIn = 0; gapsOut = 0
      activeOpacity = 1.00; inactiveOpacity = 0.96; dimInactive = false
      blurEnabled = false; blurSize = 3; blurPasses = 2; blurNoise = 0.00
      blurContrast = 0.89; blurBrightness = 1.00; blurVibrancy = 0.00
      blurPopups = false; blurXray = false; shadowEnabled = false
    } else {
      borderSize = 1; rounding = 6; gapsIn = 4; gapsOut = 9
      activeOpacity = 1.00; inactiveOpacity = 0.94; dimInactive = false
      blurEnabled = true; blurSize = 5; blurPasses = 3; blurNoise = 0.01
      blurContrast = 0.89; blurBrightness = 1.00; blurVibrancy = 0.17
      blurPopups = false; blurXray = false; shadowEnabled = false
    }
    applyNow()
  }

  Timer { id: applyDebounce; interval: 45; repeat: false; onTriggered: root.applyNow() }
  Timer { id: brightnessDebounce; interval: 35; repeat: false; onTriggered: root.applyBrightness() }
  Timer { id: gammaDebounce; interval: 45; repeat: false; onTriggered: root.applyGamma() }
  Timer { id: nightDebounce; interval: 55; repeat: false; onTriggered: root.applyNightLight() }
  Timer { id: colWidthDebounce; interval: 45; repeat: false; onTriggered: root.applyColumnWidth() }
  Timer { id: menuBorderDebounce; interval: 60; repeat: false; onTriggered: root.applyMenuBorder() }

  Process {
    id: readProc
    command: [root.helperPath, "read"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyTsv(text)
    }
  }

  Process {
    id: restoreProc
    command: [root.helperPath, "restore"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyTsv(text)
    }
  }

  Process {
    id: applyProc
    stderr: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var msg = String(text || "").trim()
        if (msg !== "") root.statusError = msg.slice(0, 140)
      }
    }
    onExited: {
      if (root.applyPending) {
        root.applyPending = false
        root.applyNow()
      }
    }
  }

  Timer {
    id: startupTimer
    interval: 600
    repeat: false
    onTriggered: root.applyStartupState()
  }

  // Second pass after login services (hyprsunset/display-settings) finish starting
  Timer {
    id: lateRestoreTimer
    interval: 3500
    repeat: false
    onTriggered: {
      if (root.autoApply && !restoreProc.running) restoreProc.running = true
    }
  }

  Component.onCompleted: {
    startupTimer.restart()
    lateRestoreTimer.restart()
  }

  onSettingsChanged: {
    if (!root.startupDone) startupTimer.restart()
  }

  onOpenedChanged: {
    if (opened) readLive()
  }

  // Bar widget button: crisp sliders icon (horizontal + vertical bar ready)
  readonly property bool vertical: root.bar ? Boolean(root.bar.vertical) : false
  readonly property int barSize: root.bar ? Number(root.bar.barSize || 0) : 0
  implicitWidth: root.vertical && root.barSize > 0 ? root.barSize : button.implicitWidth
  implicitHeight: root.vertical ? Math.max(button.implicitHeight, 26) : (root.barSize > 0 ? root.barSize : button.implicitHeight)

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰘮"
    slotSize: Style.bar.iconSlot
    useActiveColor: false
    tooltipText: strings.t("tooltip")
    onPressed: function(mouseButton) { root.toggle() }
  }

  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    contentWidth: panel.fittedContentWidth(Style.space(420))
    contentHeight: panel.fittedContentHeight(Math.min(contentCol.implicitHeight, Style.space(580)))

    Flickable {
      anchors.fill: parent
      contentWidth: width
      contentHeight: contentCol.implicitHeight
      clip: true
      boundsBehavior: Flickable.StopAtBounds
      interactive: contentHeight > height

      ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

      Column {
        id: contentCol
        width: parent.width
        spacing: Style.space(10)

        // ---------- Hero Header ----------
        Item {
          width: parent.width
          implicitHeight: Math.max(heroIcon.implicitHeight, heroLabels.implicitHeight, heroBadge.implicitHeight)

          Text {
            id: heroIcon
            textFormat: Text.PlainText
            text: "󰘮"
            color: root.fg
            font.family: root.fontFam
            font.pixelSize: Style.font.display
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
          }

          Column {
            id: heroLabels
            anchors.left: heroIcon.right
            anchors.leftMargin: Style.space(14)
            anchors.right: heroBadge.left
            anchors.rightMargin: Style.space(10)
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.space(2)

            Text {
              textFormat: Text.PlainText
              text: strings.t("title")
              color: root.fg
              font.family: root.fontFam
              font.pixelSize: Style.font.title
              font.bold: true
              elide: Text.ElideRight
              width: parent.width
            }

            Text {
              textFormat: Text.PlainText
              text: strings.t("summary")
                .arg(root.screenBrightness)
                .arg(root.nightLightOn ? root.colorTemp + "K" : "6500K")
                .arg(root.blurEnabled ? root.blurSize : "OFF")
              color: Qt.darker(root.fg, 1.4)
              font.family: root.fontFam
              font.pixelSize: Style.font.caption
              font.bold: true
              font.letterSpacing: 1.0
              elide: Text.ElideRight
              width: parent.width
            }
          }

          Text {
            id: heroBadge
            textFormat: Text.PlainText
            text: root.screenBrightness + "%"
            color: root.fg
            font.family: root.fontFam
            font.pixelSize: Style.font.heading
            font.bold: true
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
          }
        }

        PanelSeparator { foreground: root.fg }

        // ---------- Quick Visual Presets ----------
        Row {
          width: parent.width
          spacing: Style.space(6)

          PresetChip { width: (parent.width - Style.space(18)) / 4; icon: "󰚀"; label: strings.t("presetMinimal"); onTriggered: root.applyPreset("minimal") }
          PresetChip { width: (parent.width - Style.space(18)) / 4; icon: "󰂵"; label: strings.t("presetGlass"); onTriggered: root.applyPreset("glass") }
          PresetChip { width: (parent.width - Style.space(18)) / 4; icon: "󰊓"; label: strings.t("presetZen"); onTriggered: root.applyPreset("zen") }
          PresetChip { width: (parent.width - Style.space(18)) / 4; icon: "󰑓"; label: strings.t("presetDefault"); onTriggered: root.applyPreset("default") }
        }

        // ---------- 4-Tab Bar (Pantalla · Blur · Bordes · Opacidad) ----------
        Row {
          width: parent.width
          spacing: Style.space(6)

          TabButton {
            width: (parent.width - Style.space(18)) / 4
            label: strings.t("tabDisplay")
            active: root.activeTab === "display"
            onClicked: root.activeTab = "display"
          }
          TabButton {
            width: (parent.width - Style.space(18)) / 4
            label: strings.t("tabBlur")
            active: root.activeTab === "blur"
            onClicked: root.activeTab = "blur"
          }
          TabButton {
            width: (parent.width - Style.space(18)) / 4
            label: strings.t("tabBorders")
            active: root.activeTab === "borders"
            onClicked: root.activeTab = "borders"
          }
          TabButton {
            width: (parent.width - Style.space(18)) / 4
            label: strings.t("tabOpacity")
            active: root.activeTab === "opacity"
            onClicked: root.activeTab = "opacity"
          }
        }

        PanelSeparator { foreground: root.fg }

        // ---------- TAB: DISPLAY (Brillo, Luz Azul, Gamma, Animaciones) ----------
        Column {
          visible: root.activeTab === "display"
          width: parent.width
          spacing: Style.space(6)

          SliderRow {
            label: "󰃠  " + strings.t("brightness")
            value: root.screenBrightness
            minVal: 5; maxVal: 100; stepVal: 5; suffix: "%"
            onAdjusted: function(v) { root.screenBrightness = Math.round(v); root.scheduleBrightness() }
          }

          SliderRow {
            label: "󰃞  " + strings.t("gamma")
            value: root.screenGamma
            minVal: 40; maxVal: 100; stepVal: 5; suffix: "%"
            onAdjusted: function(v) { root.screenGamma = Math.round(v); root.scheduleGamma() }
          }

          ToggleRow {
            label: "󰖔  " + strings.t("nightLight")
            checked: root.nightLightOn
            onToggled: {
              root.nightLightOn = !root.nightLightOn
              if (root.nightLightOn && root.colorTemp >= 6500) root.colorTemp = 4000
              root.applyNightLight()
            }
          }

          SliderRow {
            visible: root.nightLightOn
            label: strings.t("temperature")
            value: root.colorTemp
            minVal: 2500; maxVal: 6500; stepVal: 100; suffix: "K"
            onAdjusted: function(v) {
              root.colorTemp = Math.round(v)
              root.nightLightOn = root.colorTemp < 6500
              root.scheduleNightLight()
            }
          }

          Row {
            width: parent.width
            spacing: Style.space(6)

            TabButton {
              width: (parent.width - Style.space(12)) / 3
              label: strings.t("tempDay")
              active: !root.nightLightOn || root.colorTemp >= 6300
              onClicked: root.setTempPreset(6500)
            }
            TabButton {
              width: (parent.width - Style.space(12)) / 3
              label: strings.t("tempWarm")
              active: root.nightLightOn && root.colorTemp >= 4000 && root.colorTemp < 6300
              onClicked: root.setTempPreset(4500)
            }
            TabButton {
              width: (parent.width - Style.space(12)) / 3
              label: strings.t("tempNight")
              active: root.nightLightOn && root.colorTemp < 4000
              onClicked: root.setTempPreset(3200)
            }
          }

          ToggleRow {
            label: "󰪏  " + strings.t("animations")
            checked: root.animationsEnabled
            onToggled: { root.animationsEnabled = !root.animationsEnabled; root.applyAnimations() }
          }
        }

        // ---------- TAB: BLUR (Difuminado) ----------
        Column {
          visible: root.activeTab === "blur"
          width: parent.width
          spacing: Style.space(6)

          ToggleRow {
            label: strings.t("blurEnabled")
            checked: root.blurEnabled
            onToggled: { root.blurEnabled = !root.blurEnabled; root.applyNow() }
          }
          SliderRow {
            visible: root.blurEnabled
            label: strings.t("blurSize")
            value: root.blurSize
            minVal: 1; maxVal: 36; stepVal: 1; suffix: ""
            onAdjusted: function(v) { root.blurSize = Math.round(v); root.scheduleApply() }
          }
          SliderRow {
            visible: root.blurEnabled
            label: strings.t("blurPasses")
            value: root.blurPasses
            minVal: 1; maxVal: 8; stepVal: 1; suffix: ""
            onAdjusted: function(v) { root.blurPasses = Math.round(v); root.scheduleApply() }
          }
          SliderRow {
            visible: root.blurEnabled
            label: strings.t("blurVibrancy")
            value: Math.round(root.blurVibrancy * 100)
            minVal: 0; maxVal: 100; stepVal: 5; suffix: "%"
            onAdjusted: function(v) { root.blurVibrancy = root.round2(v / 100); root.scheduleApply() }
          }
          SliderRow {
            visible: root.blurEnabled
            label: strings.t("blurContrast")
            value: Math.round(root.blurContrast * 100)
            minVal: 50; maxVal: 150; stepVal: 5; suffix: "%"
            onAdjusted: function(v) { root.blurContrast = root.round2(v / 100); root.scheduleApply() }
          }
          SliderRow {
            visible: root.blurEnabled
            label: strings.t("blurBrightness")
            value: Math.round(root.blurBrightness * 100)
            minVal: 50; maxVal: 150; stepVal: 5; suffix: "%"
            onAdjusted: function(v) { root.blurBrightness = root.round2(v / 100); root.scheduleApply() }
          }
          SliderRow {
            visible: root.blurEnabled
            label: strings.t("blurNoise")
            value: Math.round(root.blurNoise * 100)
            minVal: 0; maxVal: 15; stepVal: 1; suffix: "%"
            onAdjusted: function(v) { root.blurNoise = root.round2(v / 100); root.scheduleApply() }
          }
          ToggleRow {
            visible: root.blurEnabled
            label: strings.t("blurPopups")
            checked: root.blurPopups
            onToggled: { root.blurPopups = !root.blurPopups; root.applyNow() }
          }
          ToggleRow {
            visible: root.blurEnabled
            label: strings.t("blurXray")
            checked: root.blurXray
            onToggled: { root.blurXray = !root.blurXray; root.applyNow() }
          }
        }

        // ---------- TAB: BORDERS & GAPS ----------
        Column {
          visible: root.activeTab === "borders"
          width: parent.width
          spacing: Style.space(6)

          SliderRow {
            label: strings.t("borderSize")
            value: root.borderSize
            minVal: 0; maxVal: 6; stepVal: 1; suffix: "px"
            onAdjusted: function(v) { root.borderSize = Math.round(v); root.scheduleApply() }
          }
          SliderRow {
            label: strings.t("menuBorder")
            value: root.menuBorder
            minVal: 0; maxVal: 6; stepVal: 1; suffix: "px"
            onAdjusted: function(v) { root.menuBorder = Math.round(v); root.scheduleMenuBorder() }
          }
          SliderRow {
            label: strings.t("rounding")
            value: root.rounding
            minVal: 0; maxVal: 24; stepVal: 1; suffix: "px"
            onAdjusted: function(v) { root.rounding = Math.round(v); root.scheduleApply() }
          }
          SliderRow {
            label: strings.t("gapsIn")
            value: root.gapsIn
            minVal: 0; maxVal: 24; stepVal: 1; suffix: "px"
            onAdjusted: function(v) { root.gapsIn = Math.round(v); root.scheduleApply() }
          }
          SliderRow {
            label: strings.t("gapsOut")
            value: root.gapsOut
            minVal: 0; maxVal: 36; stepVal: 1; suffix: "px"
            onAdjusted: function(v) { root.gapsOut = Math.round(v); root.scheduleApply() }
          }
          SliderRow {
            label: strings.t("columnWidth")
            value: Math.round(root.columnWidth * 100)
            minVal: 30; maxVal: 100; stepVal: 1; suffix: "%"
            onAdjusted: function(v) { root.columnWidth = root.round2(v / 100); root.scheduleColumnWidth() }
          }
          ToggleRow {
            label: strings.t("shadowEnabled")
            checked: root.shadowEnabled
            onToggled: { root.shadowEnabled = !root.shadowEnabled; root.applyNow() }
          }
        }

        // ---------- TAB: OPACITY ----------
        Column {
          visible: root.activeTab === "opacity"
          width: parent.width
          spacing: Style.space(6)

          ToggleRow {
            label: "󰆍  " + strings.t("terminalOnly")
            subtitle: strings.t("terminalOnlyDesc")
            checked: root.terminalOnly
            onToggled: { root.terminalOnly = !root.terminalOnly; root.applyNow() }
          }
          SliderRow {
            label: strings.t("activeOpacity")
            value: Math.round(root.activeOpacity * 100)
            minVal: 50; maxVal: 100; stepVal: 2; suffix: "%"
            onAdjusted: function(v) { root.activeOpacity = root.round2(v / 100); root.scheduleApply() }
          }
          SliderRow {
            label: strings.t("inactiveOpacity")
            value: Math.round(root.inactiveOpacity * 100)
            minVal: 40; maxVal: 100; stepVal: 2; suffix: "%"
            onAdjusted: function(v) { root.inactiveOpacity = root.round2(v / 100); root.scheduleApply() }
          }
          ToggleRow {
            label: strings.t("dimInactive")
            checked: root.dimInactive
            onToggled: { root.dimInactive = !root.dimInactive; root.applyNow() }
          }
        }

        PanelSeparator { foreground: root.fg }

        // ---------- Persist across logins ----------
        ToggleRow {
          label: strings.t("persist")
          subtitle: strings.t("persistDesc")
          checked: root.autoApply
          onToggled: {
            root.autoApply = !root.autoApply
            Quickshell.execDetached([root.helperPath, "set-auto-apply", root.autoApply ? "1" : "0"])
          }
        }

        Text {
          visible: root.statusError !== ""
          width: parent.width
          textFormat: Text.PlainText
          text: root.statusError
          color: root.urgentColor
          font.family: root.fontFam
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }
      }
    }
  }

  // ---------- Reusable Components ----------

  component TabButton: BorderSurface {
    id: tb
    required property string label
    required property bool active
    signal clicked()

    height: Style.space(30)
    radius: Style.cornerRadius
    color: tb.active ? root.selectedFill : (tbMa.containsMouse ? root.hoverFill : "transparent")
    borderSpec: Border.flat(
      tb.active ? root.accentColor : Util.alpha(root.fg, 0.18),
      Style.normalBorderWidth
    )

    Text {
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: tb.label
      color: tb.active ? root.fg : Qt.darker(root.fg, 1.35)
      font.family: root.fontFam
      font.pixelSize: Style.font.caption
      font.bold: tb.active
    }

    MouseArea {
      id: tbMa
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: tb.clicked()
    }
  }

  component PresetChip: BorderSurface {
    id: chip
    required property string icon
    required property string label
    signal triggered()

    height: Style.space(42)
    radius: Style.cornerRadius
    color: chipMa.containsMouse ? root.hoverFill : "transparent"
    borderSpec: Border.flat(
      chipMa.containsMouse ? root.accentColor : Util.alpha(root.fg, 0.22),
      Style.normalBorderWidth
    )

    Column {
      anchors.centerIn: parent
      spacing: Style.space(2)

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        textFormat: Text.PlainText
        text: chip.icon
        color: chipMa.containsMouse ? root.accentColor : root.fg
        font.family: root.fontFam
        font.pixelSize: Style.font.body
      }

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        textFormat: Text.PlainText
        text: chip.label
        color: root.fg
        font.family: root.fontFam
        font.pixelSize: Style.font.caption
      }
    }

    MouseArea {
      id: chipMa
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: chip.triggered()
    }
  }

  component SliderRow: CursorSurface {
    id: srow
    required property string label
    required property real value
    required property real minVal
    required property real maxVal
    property real stepVal: 1
    property string suffix: ""
    signal adjusted(real newValue)

    readonly property real ratio: maxVal > minVal ? root.clamp((value - minVal) / (maxVal - minVal), 0, 1) : 0

    width: parent.width
    implicitHeight: Style.space(44)
    foreground: root.fg
    fill: root.hoverFill

    function snap(raw) {
      var clamped = root.clamp(raw, minVal, maxVal)
      var steps = Math.round((clamped - minVal) / stepVal)
      return root.clamp(minVal + steps * stepVal, minVal, maxVal)
    }

    Column {
      anchors.fill: parent
      anchors.leftMargin: Style.space(10)
      anchors.rightMargin: Style.space(10)
      anchors.topMargin: Style.space(5)
      anchors.bottomMargin: Style.space(5)
      spacing: Style.space(5)

      Item {
        width: parent.width
        height: labelText.implicitHeight

        Text {
          id: labelText
          textFormat: Text.PlainText
          text: srow.label
          color: root.fg
          font.family: root.fontFam
          font.pixelSize: Style.font.body
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
        }

        Row {
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(6)

          Text {
            textFormat: Text.PlainText
            text: "−"
            color: minusMa.containsMouse ? root.accentColor : Qt.darker(root.fg, 1.4)
            font.family: root.fontFam
            font.pixelSize: Style.font.body
            font.bold: true
            width: Style.space(18)
            horizontalAlignment: Text.AlignHCenter
            MouseArea {
              id: minusMa
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: srow.adjusted(srow.snap(srow.value - srow.stepVal))
            }
          }

          Text {
            textFormat: Text.PlainText
            text: String(Math.round(srow.value)) + srow.suffix
            color: root.fg
            font.family: root.fontFam
            font.pixelSize: Style.font.caption
            font.bold: true
            width: Style.space(48)
            horizontalAlignment: Text.AlignHCenter
          }

          Text {
            textFormat: Text.PlainText
            text: "+"
            color: plusMa.containsMouse ? root.accentColor : Qt.darker(root.fg, 1.4)
            font.family: root.fontFam
            font.pixelSize: Style.font.body
            font.bold: true
            width: Style.space(18)
            horizontalAlignment: Text.AlignHCenter
            MouseArea {
              id: plusMa
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: srow.adjusted(srow.snap(srow.value + srow.stepVal))
            }
          }
        }
      }

      Item {
        id: track
        width: parent.width
        height: Style.space(12)

        Rectangle {
          anchors.verticalCenter: parent.verticalCenter
          width: parent.width
          height: 4
          radius: 2
          color: Util.alpha(root.fg, 0.16)
        }

        Rectangle {
          anchors.verticalCenter: parent.verticalCenter
          width: Math.max(4, parent.width * srow.ratio)
          height: 4
          radius: 2
          color: root.accentColor
        }

        Rectangle {
          x: Math.max(0, Math.min(parent.width - width, parent.width * srow.ratio - width / 2))
          anchors.verticalCenter: parent.verticalCenter
          width: 10
          height: 10
          radius: 5
          color: root.fg
          border.width: 1.5
          border.color: root.accentColor
        }

        MouseArea {
          anchors.fill: parent
          preventStealing: true
          cursorShape: Qt.PointingHandCursor
          function updateAt(mx) {
            var r = root.clamp(mx / Math.max(1, track.width), 0, 1)
            srow.adjusted(srow.snap(srow.minVal + r * (srow.maxVal - srow.minVal)))
          }
          onPressed: function(mouse) { updateAt(mouse.x) }
          onPositionChanged: function(mouse) { if (pressed) updateAt(mouse.x) }
        }
      }
    }
  }

  component ToggleRow: CursorSurface {
    id: trow
    required property string label
    property string subtitle: ""
    required property bool checked
    signal toggled()

    width: parent.width
    implicitHeight: (subtitle !== "" ? Style.space(42) : Style.space(32))
    foreground: root.fg
    fill: root.hoverFill

    Item {
      anchors.fill: parent
      anchors.leftMargin: Style.space(10)
      anchors.rightMargin: Style.space(10)

      Column {
        anchors.left: parent.left
        anchors.right: sw.left
        anchors.rightMargin: Style.space(8)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.space(1)

        Text {
          textFormat: Text.PlainText
          text: trow.label
          color: root.fg
          font.family: root.fontFam
          font.pixelSize: Style.font.body
          elide: Text.ElideRight
          width: parent.width
        }

        Text {
          visible: trow.subtitle !== ""
          textFormat: Text.PlainText
          text: trow.subtitle
          color: Qt.darker(root.fg, 1.6)
          font.family: root.fontFam
          font.pixelSize: Style.font.caption
          elide: Text.ElideRight
          width: parent.width
        }
      }

      ToggleSwitch {
        id: sw
        checked: trow.checked
        foreground: root.fg
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        onToggled: trow.toggled()
      }
    }
  }
}
