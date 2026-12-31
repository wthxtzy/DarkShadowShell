import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: osd
    property string layoutMode: ""
    property var outputScreen: null
    property bool shown: false
    property real reveal: shown ? 1 : 0
    readonly property bool glass: Quickshell.env("RICE_UMBRIEL_LAYER_GLASS") === "1" && !Look.flat && !Look.light

    Behavior on reveal {
        NumberAnimation { duration: Look.ms(osd.shown ? 230 : 160); easing.type: Easing.OutCubic }
    }

    Connections {
        target: Wm
        function onWorkspaceLayoutChanged(layout, output) {
            if (layout !== "scrolling" && layout !== "stacking") return
            osd.outputScreen = Quickshell.screens.find(screen => screen.name === output) ?? null
            osd.layoutMode = layout
            osd.shown = true
            dismiss.restart()
        }
    }

    Timer { id: dismiss; interval: 1150; onTriggered: osd.shown = false }
    NPal { id: pal; theme: "shell"; alpha: Look.panel; cardAlpha: Look.tiles }

    screen: outputScreen ?? Mon.screen
    visible: Wm.umbriel && (shown || reveal > 0.01)
    color: "transparent"
    anchors { bottom: true }
    margins { bottom: 160 }
    implicitWidth: 250
    implicitHeight: 76
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "rice-layout-osd"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}
    NiriBlur { umbrielGlass: true; win: osd; items: [pill] }

    Rectangle {
        id: pill
        width: 222
        height: 54
        x: (parent.width - width) / 2
        y: 8 + 14 * (1 - osd.reveal)
        scale: 0.94 + 0.06 * osd.reveal
        opacity: osd.reveal
        radius: Look.sq ? 0 : height / 2
        color: osd.glass ? Qt.rgba(pal.surface.r, pal.surface.g, pal.surface.b, 0.10) : pal.surface

        Row {
            anchors.centerIn: parent
            spacing: 10
            MIcon {
                size: 20
                name: osd.layoutMode === "stacking" ? "layers" : "view_column"
                glyph: osd.layoutMode === "stacking" ? "\uf24d" : "\uf0db"
                color: pal.primary
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: osd.layoutMode === "stacking" ? "Stacking" : "Scrolling"
                color: pal.fg
                font.family: Fonts.main
                font.pixelSize: 16
                font.weight: Font.DemiBold
            }
        }
    }
}
