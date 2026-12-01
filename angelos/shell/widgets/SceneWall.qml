// omarchy: заглушка — у оригинала (SceneWall) это часть angelOS вне порта; переопределить в adapters/
import QtQuick
import Quickshell

Item {
    property var afterAge: 0
    property var afterOn: false
    property var aftershock: 0
    property var aligned
    property var approach: 0
    property var bend: 1.2
    property var blastColor: "transparent"
    property var blastGust: 0
    property var breath: 0
    property var breathOn: false
    property var builtin: false
    property var camera
    property var ch: 0
    property var cw: 0
    property var dayPalette: []
    property var depth
    property var depthBackdrop: 0
    property var depthFade: 0
    property var depthGain: 0.1
    property var depthLuma: -1
    property var depthLumaNight: -1
    property var depthReflection: ""
    property var depthText
    property var depthTexture: ""
    property var depthTextureFrom
    property var dir: ""
    property var edge: 0
    property var emitters
    property var eventAge: 0
    property var eventOn: false
    property var fire
    property var fireFade: 0
    property var fireRise: 0
    property var fires
    property var flame
    property var flash: 0
    property var flexImage
    property var flexPath: ""
    property var flexReady: false
    property var follow: true
    property var glowBlast: 0
    property var glowNear: 0
    property var hasWaves: false
    property var hat: 0
    property var hatAt: -1
    property var hatSeed: 0
    property var holdFile: ""
    property var holdImage
    property var holdReady: false
    property var holdRev: 0
    property var k: 0
    property var kick: 0
    property var kickFrom
    property var kickSlot: 0
    property var kicksAt
    property var kicksGain
    property var kicksHype
    property var kicksOnWidgets
    property var kicksPunch
    property var kicksRate
    property var kicksX
    property var kicksY
    property var lastTime: 0
    property var layers
    property var layersLoaded: false
    property var lightImage
    property var lightReady: false
    property var loadedFor: ""
    property var loadedOnce: false
    property var margin: 8
    property var modifiers
    property var mods: []
    property var modsGain: 1
    property var modsOn: false
    property var modsOverride: null
    property var moving: false
    property var near: null
    property var nearColor: "transparent"
    property var nearPath: ""
    property var nightEventInfo
    property var nightInfo
    property var nightMix: 0
    property var nightPalette: []
    property var ox: 0
    property var oy: 0
    property var palette
    property var pan: 1
    property var panShift
    property var plantDepth
    property var pointer
    property var pulse: 0
    property var scene: null
    property var sceneText: ""
    property var screenHit: 0
    property var seed: 0.5
    property var shockAge: 0
    property var shockFrom
    property var shockSpeed: 420
    property var snare: 0
    property var snareAt: -1
    property var stars
    property var still: false
    property var strength: 1
    property var time: 0
    property var tints
    property var twilightInfo
    property var twilightKind: "dusk"
    property var twilightMix: 0
    property var variant: 0
    property var wind: 0.35
    property var windDir: 1
    property var windNow: 0
    property var zoneA
    property var zoneB
    property var zoneC
    property var zoneD
    property var zoneMods
    property var zonesAt
    property var zonesGain
    property var zonesRelease
    function coverAt(r, plane) { return false }
    function coverShares(r) { return false }
    function drum(source, gain, punch, hype) { return false }
    function gust(t) { return false }
    function hash(n) { return false }
    function kickNow(gain, punch, hype) { return false }
    function layersAt(r) { return false }
    function modCenter(m) { return false }
    function noise(x) { return false }
    function paletteNear(lum, sat) { return false }
    function planeFor(r, cover) { return false }
    function reloadScene() { return false }
    function ringNow(from, gain, punch, hype, rate, widgets) { return false }
    function shiftAt(plane) { return false }
    function slotOf(v, i, x) { return false }
    function smooth(x) { return false }
    function windAt(t) { return false }
    function zoneRect(i) { return false }
}
