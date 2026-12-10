import QtQuick
import QtQuick.Effects
import Qt.labs.folderlistmodel

// One animated 1-bit sprite: the two frames (a/b) of `anim` for `form`,
// tinted live with the theme's colors. If an animation's frames are not in
// assets/sprites/ yet, it falls back (to `fallbackAnim`, then to the form's
// idle, which always exists) — so sprites can land in the repo gradually
// without ever breaking a view.
Item {
  id: root

  property string form: "egg"
  property string anim: "idle"
  // What to try when `anim`'s frames are missing (e.g. "walk" for a climb).
  property string fallbackAnim: "idle"
  property int frameMs: 500
  property bool playing: true
  property color tint: "white"
  property bool mirrored: false

  property int frame: 0
  // The animation actually shown once fallbacks are applied. Checked against
  // the files in assets/sprites/ before loading, so a sprite that isn't drawn
  // yet never logs a "Cannot open" warning. Until the folder is read, idle.
  readonly property string resolvedAnim: {
    if (spriteFiles.status !== FolderListModel.Ready) return "idle"
    if (hasAnim(anim)) return anim
    if (hasAnim(fallbackAnim)) return fallbackAnim
    return "idle"
  }

  function hasAnim(a) {
    return spriteFiles.indexOf(Qt.resolvedUrl("assets/sprites/" + form + "_" + a + "_a.png")) >= 0
  }

  function restart() {
    frame = 0
  }

  FolderListModel {
    id: spriteFiles
    folder: Qt.resolvedUrl("assets/sprites/")
    nameFilters: ["*.png"]
    showDirs: false
  }

  onAnimChanged: restart()
  onFormChanged: restart()

  Image {
    id: image
    anchors.fill: parent
    source: Qt.resolvedUrl("assets/sprites/" + root.form + "_" + root.resolvedAnim
      + "_" + (root.frame === 0 ? "a" : "b") + ".png")
    // Nearest-neighbour scaling keeps the pixels crisp.
    smooth: false
    mipmap: false
    fillMode: Image.PreserveAspectFit
    mirror: root.mirrored
    visible: false
  }

  MultiEffect {
    anchors.fill: image
    source: image
    colorization: 1
    colorizationColor: root.tint
  }

  Timer {
    interval: root.frameMs
    running: root.playing && root.visible
    repeat: true
    onTriggered: root.frame = root.frame === 0 ? 1 : 0
  }
}
