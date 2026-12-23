import QtQuick
import "../../.."

// caelestia: уведомления принимает kamradsmeshnyavy.notifications, рисует райс (см. DrawnCard)
DrawnCard {
  property var settings
  property var row
  active: NotifService.popupsEnabled
  icon: active ? "notifications_active" : "notifications"
  title: Tr.t("Notification popups")
  chip: active ? Tr.t("Drawn by Caelestia") : Tr.t("Drawn by the usual plugin")
  about: Tr.t("The notifications plugin receives and keeps them; the toasts and the list are Caelestia's")
}
