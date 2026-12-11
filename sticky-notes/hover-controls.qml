import QtQuick
import QtQml.Models

Item {
    id: controller
    implicitWidth: 0
    implicitHeight: 0
    property var bar
    property var slotsToHide: []
    readonly property var host: { for (let p = parent; p; p = p.parent) if ('pool' in p && 'owner' in p) return p; return null }
    readonly property Item strip: {
        for (let p = parent; p; p = p.parent) {
            if (p.width >= Screen.width - 2 && p.height > 0 && p.height < 100) return p
        }
        return null
    }
    HoverHandler { id: hover; parent: controller.strip }
    function sync() {
        const pool = host && host.pool
        if (!pool) return
        const found = Object.values(pool.hosts).filter(h => h && h.owner && h.entry && h.entry.hoverOnly === true).map(h => h.owner)
        if (found.length !== slotsToHide.length || found.some((s,i) => s !== slotsToHide[i])) slotsToHide = found
    }
    Timer { running: true; repeat: true; interval: 1000; triggeredOnStart: true; onTriggered: controller.sync() }
    Instantiator {
        model: controller.slotsToHide
        delegate: Binding {
            required property var modelData
            target: modelData
            property: 'visible'
            value: controller.strip === null || hover.hovered
        }
    }
}
