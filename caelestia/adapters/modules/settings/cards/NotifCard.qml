import QtQuick
import "../../.."

// caelestia: уведомления принимает kamradsmeshnyavy.notifications, рисует райс (см. DrawnCard)
DrawnCard {
  property var settings
  property var row
  active: NotifService.popupsEnabled
  icon: active ? "notifications_active" : "notifications"
  title: "Notification popups"
  chip: active ? "Drawn by Caelestia" : "Drawn by the usual plugin"
  about: "The notifications plugin receives and keeps them; the toasts and the list are Caelestia's"
}
