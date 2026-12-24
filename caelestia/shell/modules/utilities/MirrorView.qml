import QtQuick
import QtMultimedia
import "../.."

// caelestia: картинка с камеры. Загружается, только пока зеркало включено: вместе с ней уходит и камера, и QtMultimedia.
Item {
  id: root
  readonly property int cameras: devices.videoInputs.length
  property string problem: cameras ? "" : Tr.t("No camera found")
  function photo() { shot.captureToFile(MirrorService.photoPath()) }
  MediaDevices { id: devices }
  CaptureSession {
    videoOutput: out
    camera: Camera {
      active: true
      cameraDevice: devices.videoInputs[MirrorService.device % Math.max(1, root.cameras)] || devices.defaultVideoInput
      onErrorOccurred: (error, text) => { root.problem = Tr.t("The camera is busy or unavailable"); console.warn("caelestia: камера:", text) }
    }
    imageCapture: ImageCapture {
      id: shot
      onImageSaved: (id, path) => Toaster.toast(Tr.t("Photo saved"), path.split("/").pop(), "photo_camera", "success")
      onErrorOccurred: (id, error, text) => Toaster.toast(Tr.t("The photo was not saved"), text, "error", "error")
    }
  }
  VideoOutput {
    id: out
    anchors.fill: parent
    fillMode: VideoOutput.PreserveAspectCrop
    transform: Scale { origin.x: out.width / 2; xScale: MirrorService.flipped ? -1 : 1 }
  }
}
