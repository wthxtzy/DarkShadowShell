import QtQuick
import Quickshell
import Quickshell.Io

Column {
    id: glass
    spacing: 8

    property var values: null
    property string error: ""
    readonly property string helper: Quickshell.env("HOME") + "/.local/bin/rice-umbriel-glass"

    function request(args) {
        if (worker.running) return
        glass.error = ""
        worker.command = [glass.helper].concat(args)
        worker.running = true
    }

    Component.onCompleted: request(["state"])

    Process {
        id: worker
        stdout: StdioCollector { id: reply }
        onExited: function(code) {
            try {
                const result = JSON.parse(reply.text)
                if (code || result.error) {
                    glass.error = result.error || "Umbriel не применил параметры стекла."
                    return
                }
                glass.values = result
            } catch (_) {
                glass.error = "Не удалось загрузить параметры стекла Umbriel."
            }
        }
    }

    SectionTitle { text: "Жидкое стекло" }

    Repeater {
        model: [
            { key: "glass", label: "Прозрачность стекла", desc: "Ослабляет оттенок стекла и блики по краям.", initial: 65 },
            { key: "background", label: "Прозрачность фона", desc: "Показывает больше обоев и окон за стеклом.", initial: 100 },
            { key: "darkening", label: "Затемнение фона", desc: "Приглушает фон за стеклом, сохраняя яркость текста и значков.", initial: 0 }
        ]
        delegate: SliderRow {
            required property var modelData
            width: glass.width
            enabled: glass.values !== null && !worker.running
            label: modelData.label
            desc: modelData.desc
            from: 0
            to: 100
            step: 1
            unit: "%"
            dflt: modelData.initial
            value: glass.values === null ? dflt : glass.values[modelData.key]
            onCommitted: function(value) { glass.request(["set", modelData.key, String(Math.round(value))]) }
        }
    }

    T {
        visible: glass.error !== ""
        width: parent.width
        text: glass.error
        wrapMode: Text.Wrap
        color: M3.error
    }
}
