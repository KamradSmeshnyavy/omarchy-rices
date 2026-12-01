import QtQuick
import Quickshell

// Плитка бара круга Ада его же шейдером (widgets/HellTexture.qml → shaders/hell_texture.frag): build.py зовёт
//   QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=rhi QSG_RHI_BACKEND=opengl QT_SCALE_FACTOR=1 \
//   ANG_SHELL=…/shell ANG_SPEC='{"texture":"ash","colors":[…],"scale":8,…}' ANG_OUT=…/angelos-bar.png ANG_W=512 ANG_H=40 \
//   quickshell -n -p tools/bar-texture
ShellRoot {
    FloatingWindow {
        id: win
        implicitWidth: Number(Quickshell.env("ANG_W") || 512)
        implicitHeight: Number(Quickshell.env("ANG_H") || 40)
        color: "black"
        Loader {
            id: tex
            anchors.fill: parent
            Component.onCompleted: setSource("file://" + Quickshell.env("ANG_SHELL") + "/widgets/HellTexture.qml", {
                "spec": JSON.parse(Quickshell.env("ANG_SPEC") || "{}")
            })
        }
        Timer {
            interval: 800
            running: true
            onTriggered: {
                if (!tex.item) {
                    console.log("ANG-TEX-ERR no item")
                    Qt.quit()
                    return
                }
                tex.item.grabToImage(r => {
                    console.log(r.saveToFile(Quickshell.env("ANG_OUT")) ? "ANG-TEX-OK" : "ANG-TEX-ERR save")
                    Qt.quit()
                })
            }
        }
    }
}
