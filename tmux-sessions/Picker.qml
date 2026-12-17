import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

// Super+Alt+Return: list tmux sessions, pick one with the arrow keys, and
// open it in a terminal. The default session comes first (attached if it
// runs, created if not), then the other running sessions by last activity,
// then a fresh session.
Item {
  id: root

  property var shell: null
  property var manifest: null

  property bool opened: false
  property var rows: Model.buildRows([])
  property int selectedIndex: 0
  property bool loading: false
  // Name of the session waiting for a yes/no after Shift+Delete, or "".
  property string confirmKill: ""

  // Same surface tokens as the Omarchy menu, so themes style both alike.
  property color background: Commons.Color.menu.background
  property color foreground: Commons.Color.menu.text
  property color border: Commons.Color.menu.border
  property var borderSpec: Border.surfaceSpec("menu", "border", border, Math.max(1, Style.space(2)))
  property color scrim: Commons.Color.menu.scrim
  property color selectedBackground: Commons.Color.menu.selectedBackground
  property color selectedText: Commons.Color.menu.selectedText
  property color urgent: Commons.Color.urgent
  property string fontFamily: Style.font.menuFamily
  property int contentMargin: Style.spacing.panelPadding
  property int rowHeight: Math.max(Style.space(44), Style.font.heading + Style.spacing.controlPaddingY * 2)
  property int headerHeight: Math.max(Style.space(30), Style.font.title + Style.spacing.controlPaddingY)
  property int footerHeight: Style.font.caption + Style.spacing.sm
  property int maxVisibleRows: 9

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  function open(payloadJson) {
    root.rows = Model.buildRows([])
    root.selectedIndex = 0
    root.confirmKill = ""
    root.opened = true
    refresh()
    Qt.callLater(function() { if (root.opened) keyCatcher.forceActiveFocus() })
  }

  function close() {
    root.opened = false
    root.confirmKill = ""
    if (listProc.running) listProc.running = false
  }

  function dismiss() {
    root.close()
    if (root.shell && typeof root.shell.hide === "function")
      root.shell.hide((root.manifest && root.manifest.id) || "omar.tmux-session")
  }

  function toggle() {
    if (root.opened) root.dismiss()
    else root.open("{}")
  }

  function refresh() {
    if (listProc.running) return
    root.loading = true
    listProc.running = true
  }

  function applySessions(raw) {
    root.rows = Model.buildRows(Model.parseSessions(raw))
    if (root.selectedIndex >= root.rows.length) root.selectedIndex = root.rows.length - 1
  }

  function select(delta) {
    var count = root.rows.length
    if (count === 0) return
    pointerGate.reset()
    root.selectedIndex = (root.selectedIndex + delta + count) % count
    list.positionViewAtIndex(root.selectedIndex, ListView.Contain)
  }

  function selectAt(index) {
    if (index < 0 || index >= root.rows.length) return
    pointerGate.reset()
    root.selectedIndex = index
    list.positionViewAtIndex(index, ListView.Contain)
  }

  function activate(index) {
    var cmd = Model.commandFor(root.rows[index])
    if (!cmd) return
    root.dismiss()
    Quickshell.execDetached(["omarchy-launch-terminal"].concat(cmd))
  }

  // Shift+Delete asks first; only a running session can be killed.
  function askKill(index) {
    var row = root.rows[index]
    if (!row || !row.running || row.kind === "new") return
    root.confirmKill = row.name
  }

  function doKill() {
    var name = root.confirmKill
    root.confirmKill = ""
    if (name === "" || killProc.running) return
    killProc.command = ["tmux", "kill-session", "-t", "=" + name]
    killProc.running = true
  }

  function rowTitle(row) {
    return row.kind === "new" ? strings.t("newSession") : row.name
  }

  function rowDetail(row) {
    if (row.kind === "new") return strings.t("newSessionHint")
    if (!row.running) return strings.t("notRunning")
    var detail = strings.tn("windows", row.windows).arg(Commons.I18n.formatNumber(row.windows))
    if (row.attached) detail += " · " + strings.t("attached")
    return detail
  }

  // tmux exits non-zero with nothing on stdout when no server is running;
  // the rows then keep only the default and new-session entries.
  Process {
    id: listProc
    command: ["tmux", "list-sessions", "-F", Model.LIST_FORMAT]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: if (root.opened) root.applySessions(text)
    }
    onExited: root.loading = false
  }

  Process {
    id: killProc
    onExited: if (root.opened) root.refresh()
  }

  PointerMoveGate {
    id: pointerGate
    referenceItem: card
  }

  OverlayWindow {
    id: panel
    shown: root.opened
    WlrLayershell.namespace: "omar-tmux-session"

    Rectangle {
      anchors.fill: parent
      color: root.scrim
    }

    MouseArea {
      anchors.fill: parent
      onClicked: root.dismiss()
    }

    BorderSurface {
      id: card
      width: Math.min(Style.space(460), panel.width - Style.gapsOut * 2)
      height: Math.min(panel.height - Style.gapsOut * 2,
        card.contentTopInset + card.contentBottomInset
        + root.headerHeight + root.footerHeight + Style.spacing.md * 2
        + root.rowHeight * Math.min(root.rows.length, root.maxVisibleRows))
      radius: Style.cornerRadius
      anchors.centerIn: parent
      color: root.background
      borderSpec: root.borderSpec
      padding: root.contentMargin

      MouseArea { anchors.fill: parent; onClicked: {} }

      Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true

        Keys.priority: Keys.BeforeItem
        // Shift+Delete is Qt's standard Cut shortcut and is offered as a
        // shortcut first; claim it here so it reaches onPressed.
        Keys.onShortcutOverride: function(event) {
          if (event.key === Qt.Key_Delete) event.accepted = true
        }
        Keys.onPressed: function(event) {
          var key = event.key
          if (root.confirmKill !== "") {
            if (key === Qt.Key_Return || key === Qt.Key_Enter || key === Qt.Key_Y) root.doKill()
            else if (key === Qt.Key_Escape || key === Qt.Key_N) root.confirmKill = ""
            event.accepted = true
            return
          }
          if (key === Qt.Key_Delete && (event.modifiers & Qt.ShiftModifier)) {
            root.askKill(root.selectedIndex)
          } else if (key === Qt.Key_Escape) {
            root.dismiss()
          } else if (key === Qt.Key_Up || key === Qt.Key_K || (key === Qt.Key_Tab && (event.modifiers & Qt.ShiftModifier)) || key === Qt.Key_Backtab) {
            root.select(-1)
          } else if (key === Qt.Key_Down || key === Qt.Key_J || key === Qt.Key_Tab) {
            root.select(1)
          } else if (key === Qt.Key_Home) {
            root.selectAt(0)
          } else if (key === Qt.Key_End) {
            root.selectAt(root.rows.length - 1)
          } else if (key === Qt.Key_Return || key === Qt.Key_Enter) {
            root.activate(root.selectedIndex)
          } else if (key >= Qt.Key_1 && key <= Qt.Key_9) {
            root.activate(key - Qt.Key_1)
          } else {
            return
          }
          event.accepted = true
        }
      }

      Column {
        anchors.fill: parent
        anchors.topMargin: card.contentTopInset
        anchors.rightMargin: card.contentRightInset
        anchors.bottomMargin: card.contentBottomInset
        anchors.leftMargin: card.contentLeftInset
        spacing: Style.spacing.md

        Text {
          width: parent.width
          height: root.headerHeight
          verticalAlignment: Text.AlignVCenter
          textFormat: Text.PlainText
          text: strings.t("title")
          color: root.foreground
          opacity: 0.7
          font.family: root.fontFamily
          font.pixelSize: Style.font.title
          elide: Text.ElideRight
        }

        ListView {
          id: list
          width: parent.width
          height: parent.height - root.headerHeight - root.footerHeight - parent.spacing * 2
          model: root.rows
          clip: true
          boundsBehavior: Flickable.StopAtBounds

          delegate: Rectangle {
            id: rowItem
            required property int index
            required property var modelData
            readonly property bool current: index === root.selectedIndex
            readonly property bool doomed: current && root.confirmKill !== ""
            readonly property color textColor: doomed ? root.urgent : current ? root.selectedText : root.foreground

            width: list.width
            height: root.rowHeight
            radius: Style.cornerRadius
            color: current ? root.selectedBackground : "transparent"

            Text {
              id: glyph
              anchors.left: parent.left
              anchors.leftMargin: Style.spacing.md
              anchors.verticalCenter: parent.verticalCenter
              width: Style.font.heading * 1.6
              textFormat: Text.PlainText
              text: rowItem.modelData.kind === "new" ? "\u{F0415}" : "\u{F018D}"
              color: rowItem.textColor
              opacity: rowItem.modelData.running || rowItem.modelData.kind === "new" ? 1 : 0.6
              font.family: root.fontFamily
              font.pixelSize: Style.font.heading
            }

            Column {
              anchors.left: glyph.right
              anchors.right: number.left
              anchors.rightMargin: Style.spacing.md
              anchors.verticalCenter: parent.verticalCenter

              Row {
                width: parent.width
                spacing: Style.spacing.sm

                Text {
                  id: nameText
                  width: Math.min(implicitWidth, parent.width - (badge.visible ? badge.width + parent.spacing : 0))
                  textFormat: Text.PlainText
                  text: root.rowTitle(rowItem.modelData)
                  color: rowItem.textColor
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.body
                  font.bold: true
                  elide: Text.ElideRight
                }

                Text {
                  id: badge
                  visible: rowItem.modelData.kind === "default"
                  anchors.baseline: nameText.baseline
                  textFormat: Text.PlainText
                  text: strings.t("default")
                  color: rowItem.textColor
                  opacity: 0.6
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                }
              }

              Text {
                width: parent.width
                textFormat: Text.PlainText
                text: root.rowDetail(rowItem.modelData)
                color: rowItem.textColor
                opacity: 0.65
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                elide: Text.ElideRight
              }
            }

            Text {
              id: number
              anchors.right: parent.right
              anchors.rightMargin: Style.spacing.md
              anchors.verticalCenter: parent.verticalCenter
              visible: rowItem.index < 9
              textFormat: Text.PlainText
              text: String(rowItem.index + 1)
              color: rowItem.textColor
              opacity: 0.45
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
            }

            MouseArea {
              id: mouseArea
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onPositionChanged: function(mouse) {
                if (root.confirmKill === "" && pointerGate.moved(mouseArea, mouse)) root.selectedIndex = rowItem.index
              }
              onClicked: if (root.confirmKill === "") root.activate(rowItem.index)
            }
          }
        }

        Text {
          width: parent.width
          height: root.footerHeight
          verticalAlignment: Text.AlignVCenter
          horizontalAlignment: Text.AlignHCenter
          textFormat: Text.PlainText
          text: root.confirmKill !== ""
            ? strings.t("confirmKill").arg(root.confirmKill)
            : strings.t("hint")
          color: root.confirmKill !== "" ? root.urgent : root.foreground
          opacity: root.confirmKill !== "" ? 1 : 0.45
          font.bold: root.confirmKill !== ""
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          elide: Text.ElideRight
        }
      }
    }
  }
}
