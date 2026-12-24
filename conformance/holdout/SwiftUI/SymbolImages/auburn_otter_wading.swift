// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Sizes {
    var values: [Int: [Double]] = [:]
}

private struct Item {
    let id: Int
    let name: String
    let font: Font?
    let scale: Image.Scale
}

// The natural size of each resizable symbol: its size when neither axis is offered one.
@MainActor
private func measure(_ items: [Item]) -> [Int: [Double]] {
    let sizes = Sizes()
    let host = UIHostingController(rootView: ZStack {
        ForEach(items, id: \.id) { item in
            Image(systemName: item.name)
                .resizable()
                .background(GeometryReader { proxy in
                    let _ = (sizes.values[item.id] = [Double(proxy.size.width), Double(proxy.size.height)])
                    Color.clear
                })
                .fixedSize()
                .font(item.font)
                .imageScale(item.scale)
        }
    })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    return sizes.values
}

// One row for each name, one [width, height] for each configuration in order.
@MainActor
private func record(_ r: Recorder, _ names: [String], _ configurations: [(Font?, Image.Scale)]) {
    var items: [Item] = []
    for name in names {
        for (font, scale) in configurations {
            items.append(Item(id: items.count, name: name, font: font, scale: scale))
        }
    }
    let found = measure(items)
    r.record("sizeCount", found.count)
    for (index, name) in names.enumerated() {
        let start = index * configurations.count
        let row = (start..<(start + configurations.count)).compactMap { found[$0] }
        if row.count == configurations.count { r.record(name, row, as: .geometry) }
    }
}

@MainActor
func probe_SwiftUI_SymbolImages_auburn_otter_wading(_ r: Recorder) {
    let names: [String] = [
        "chevron.right", "network", "wifi", "key.horizontal",
        "c.circle", "text.cursor", "globe.americas.fill", "text.page.fill",
        "doc.richtext", "sun.max", "hand.thumbsdown", "minus.square",
        "slash.circle", "dollarsign.circle.fill", "photo.badge.plus.fill", "plus.circle",
        "photo.badge.plus", "gauge.with.dots.needle.33percent", "arrow.up.to.line", "rectangle.and.pencil.and.ellipsis",
        "bolt.trianglebadge.exclamationmark.fill", "line.3.horizontal.decrease.circle.fill", "ellipsis.circle", "list.bullet.below.rectangle",
        "exclamationmark.octagon", "scroll", "paperclip", "3.circle.fill",
        "graduationcap.fill", "speaker.slash", "faceid", "doc.badge.plus",
        "waveform.path", "line.horizontal.3.decrease.circle", "photo.on.rectangle.angled.fill", "chart.pie.fill",
        "arrow.uturn.down", "book.closed", "circle.slash", "text.badge.minus",
        "folder.badge.gearshape", "externaldrive.fill.badge.icloud", "circle.grid.2x2.fill", "globe",
        "arrow.backward", "checkmark.rectangle", "storefront", "code.on.square",
        "app.badge.fill", "triangle.fill", "line.3.horizontal.decrease.circle", "repeat.1",
        "calendar.badge.plus", "sidebar.right", "camera.circle", "arrowshape.turn.up.left.fill",
        "speaker.wave.2.fill", "eye", "lock.rotation", "arrow.uturn.forward",
        "rectangle.expand.vertical", "arrow.up.forward.square", "checkmark.square.fill", "plus.message.fill",
        "link", "building.columns", "arrow.turn.up.left", "phone",
        "arrow.clockwise.icloud", "pause.fill"]
    let configurations: [(Font?, Image.Scale)] = [(nil, .medium)]
    record(r, names, configurations)
}
