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
func probe_SwiftUI_SymbolImages_natural_size_default_000(_ r: Recorder) {
    let names: [String] = [
        "xmark", "checkmark", "trash", "plus",
        "square.and.arrow.up", "chevron.right", "ellipsis", "info.circle",
        "chevron.forward", "pencil", "arrow.clockwise", "safari",
        "chevron.down", "circle", "checkmark.circle", "doc.on.doc",
        "magnifyingglass", "lock", "calendar", "camera",
        "chevron.left", "exclamationmark.triangle", "link", "star",
        "arrow.2.squarepath", "at", "person.crop.circle", "sparkles",
        "arrow.up", "chevron.backward", "eye", "folder",
        "list.bullet", "photo.on.rectangle.angled", "arrow.up.arrow.down", "clock",
        "gear", "gearshape", "line.3.horizontal.decrease.circle", "photo",
        "questionmark.circle", "waveform", "bookmark", "chevron.up.chevron.down",
        "doc", "eye.slash", "globe", "bell",
        "person.badge.plus", "quote.opening", "server.rack", "tray",
        "xmark.circle", "arrow.down.circle", "arrow.uturn.down", "arrowshape.up.circle",
        "bird", "chart.bar", "doc.text", "gearshape.arrow.triangle.2.circlepath",
        "message", "number", "speaker.slash", "square.grid.2x2",
        "arrow.down", "arrow.forward", "arrow.up.right", "arrowshape.turn.up.left",
        "box.truck", "clock.arrow.circlepath", "ellipsis.circle", "exclamationmark.circle",
        "fork.knife", "iphone", "minus.circle", "network.badge.shield.half.filled",
        "paintpalette", "person.badge.minus", "plus.circle", "questionmark",
        "quote.bubble", "repeat", "xmark.icloud.fill", "antenna.radiowaves.left.and.right",
        "applewatch.radiowaves.left.and.right", "doc.on.clipboard", "doc.richtext", "exclamationmark.bubble",
        "gobackward.10", "goforward.10", "heart", "livephoto",
        "lock.open", "moon", "network", "paperplane",
        "photo.on.rectangle", "pin", "rectangle.portrait.and.arrow.right", "square",
        "square.and.pencil", "wifi.exclamationmark", "archivebox", "arrow.left",
        "arrow.right", "arrow.triangle.2.circlepath", "bell.slash", "books.vertical",
        "bubble.left.and.bubble.right", "bubble.left.and.text.bubble.right", "building.2", "building.columns",
        "captions.bubble", "chevron.up", "document.on.document", "dot.radiowaves.right",
        "folder.badge.plus", "forward.end", "largecircle.fill.circle", "lock.rotation",
        "pencil.and.scribble", "person", "person.2", "person.3",
        "person.crop.circle.badge.xmark", "photo.badge.exclamationmark", "questionmark.square.dashed", "repeat.1"]
    let configurations: [(Font?, Image.Scale)] = [(nil, .medium)]
    record(r, names, configurations)
}
