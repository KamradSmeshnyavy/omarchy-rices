import QtQuick
import ".."

// Замена его Handover.qml: у него это клоны плагинов Omarchy (уведомления, OSD, блокировка), которые затёрли бы наши
// kamradsmeshnyavy.{notifications,osd,lock}. Здесь ничего не ставится: ready всегда false, поэтому maybeInstall() у
// наследников (NotifHandover, OsdHandover, LockService) не срабатывает. Стыковка с нашими плагинами — в них самих.
QtObject {
  id: root

  property string script
  property var installArgs: []
  property string configKey
  property var stockPaths: []
  property string title

  property bool ready: false
  property var fields: ({})
  readonly property string clone: ""
  readonly property bool cloneEnabled: false
  readonly property bool stale: false
  readonly property string staleFiles: ""
  property bool busy: false
  property string error: ""
  property string lastAction: ""
  property string lastReason: ""
  readonly property bool fellBack: false
  property string version: ""

  signal changed

  function refresh() {}
  function install() {}
  function remove() {}
  function check() {}
}
