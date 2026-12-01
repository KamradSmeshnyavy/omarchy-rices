// omarchy: заглушка — у оригинала (Phone) это часть angelOS вне порта; переопределить в adapters/
import QtQuick
import Quickshell

Item {
    property var answer: ""
    property var antenna: 0
    property var antennaFoot
    property var antennaLen: 0
    property var antennaTip
    property var around
    property var bar: false
    property var bars: 0
    property var bh: 0
    property var buzzLeft: 0
    property var buzzTick: 0
    property var buzzTurn: 0
    property var buzzX: 0
    property var charm: ""
    property var crackedNow: false
    property var cx: 0
    property var cy: 0
    property var deskCrack: null
    property var dragging: false
    property var edge: "right"
    property var eye: 0
    property var faceFrom
    property var faceT: 0
    property var flownFor: 0
    property var flyX: 0
    property var flyY: 0
    property var flying: false
    property var g: 0
    property var gems: ""
    property var glass: "transparent"
    property var halfH: 0
    property var halfW: 0
    property var held: false
    property var hell: false
    property var hingeAt
    property var hint: ""
    property var hitBox
    property var hovering: false
    property var ink: "transparent"
    property var k: 0
    property var keyNames
    property var knockAt: 0
    property var lastAt: 0
    property var lastLid: 0
    property var leanX: 0
    property var leanY: 0
    property var lh: 0
    property var lid: 180
    property var lidSpeed: 0
    property var lidTopAt
    property var lidUp: false
    property var lift: 0
    property var light
    property var lightLcd: false
    property var lit: "transparent"
    property var metal: false
    property var model: ""
    property var now
    property var offX: 0
    property var offY: 0
    property var pivot
    property var plugBox
    property var portAt
    property var pose
    property var power: 0
    property var present: false
    property var pressAt
    property var restFor: 0
    property var restX: 0
    property var restY: 0
    property var ringingHere: false
    property var rot
    property var screenDim: "transparent"
    property var screenH: 0
    property var screenInk: "transparent"
    property var screenOn: false
    property var screenW: 0
    property var screenWall: ""
    property var shakes: 0
    property var shellColor: "transparent"
    property var shellLook: ""
    property var sideAnswered: false
    property var slide: 1
    property var soft
    property var spin
    property var sticker: ""
    property var strapAngle: 0
    property var strapAt
    property var strapIdle: 0
    property var strapLen: 0
    property var strapSpin: 0
    property var strapWas: null
    property var stripBox
    property var taco: false
    property var tangled: false
    property var tb: 0
    property var tiltX: 0
    property var tiltY: 0
    property var tip: ""
    property var tl: 0
    property var torch: false
    property var trim: "transparent"
    property var turn: 0
    property var turnFrom: null
    property var turnRate: 0.25
    property var turning: false
    property var twinkle: 0
    property var w: 0
    property var wiggleX: 0
    property var wind: 0
    signal gone()
    function angleAt(px, py) { return false }
    function ask() { return false }
    function clamp(v, a, b) { return false }
    function comeIn() { return false }
    function corners() { return false }
    function crackDesk(x, y) { return false }
    function dropLid() { return false }
    function faceUp() { return false }
    function faces() { return false }
    function fall() { return false }
    function goAway() { return false }
    function goHome(wait) { return false }
    function grabLid(item, mx, my) { return false }
    function handSpeed(f) { return false }
    function holdFace(item, on) { return false }
    function key(k) { return false }
    function knock(p, centre, n, e, v) { return false }
    function leaf(step) { return false }
    function lean(px, py) { return false }
    function modelNow() { return false }
    function pickUp() { return false }
    function pullAntenna(item, mx, my) { return false }
    function pullLid(item, mx, my) { return false }
    function rebuild() { return false }
    function release(vx, vy) { return false }
    function shaded(c, s) { return false }
    function swingTo(a) { return false }
    function turnBy(axis, rad) { return false }
    function turnEnd() { return false }
    function turnGain(v) { return false }
    function turnMove(item, mx, my) { return false }
    function turnStart(item, mx, my) { return false }
    function turnStep() { return false }
    function wiggle() { return false }
}
