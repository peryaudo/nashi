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
func probe_SwiftUI_SymbolImages_breezy_otter_wading(_ r: Recorder) {
    let names: [String] = [
        "bookmark", "tag", "chart.line.uptrend.xyaxis", "speaker.wave.2",
        "chevron.left.forwardslash.chevron.right", "photo.fill", "square.stack.fill", "arrow.up.arrow.down",
        "person.3", "book.pages", "rectangle.stack.badge.minus", "birthday.cake",
        "bird.fill", "rectangle.grid.2x2.fill", "person.crop.circle", "dot.radiowaves.right",
        "arrow.up.right.square", "poweroutlet.type.b", "arrow.up.and.down.text.horizontal", "trash.fill",
        "person.fill.viewfinder", "calendar", "books.vertical", "arrow.down.right",
        "pencil.slash", "star.circle", "star.fill", "multiply.circle.fill",
        "arrow.clockwise", "square", "3.circle", "list.bullet.rectangle",
        "newspaper", "textformat.superscript", "hourglass.tophalf.fill", "trash",
        "livephoto", "video", "icloud.and.arrow.up", "arrow.up.arrow.down.circle",
        "text.append", "flask.fill", "square.grid.3x3.fill", "antenna.radiowaves.left.and.right",
        "sidebar.left", "hand.raised", "clock.arrow.2.circlepath", "shield.checkered",
        "clear.fill", "lock.circle.fill", "network.badge.shield.half.filled", "pencil.line",
        "flask", "chart.bar.xaxis", "person.slash", "backward.end.fill",
        "hare.fill", "arrowshape.turn.up.left", "laptopcomputer.and.arrow.down", "envelope.badge",
        "book", "multiply", "xmark.octagon.fill", "externaldrive.fill",
        "gearshape.arrow.triangle.2.circlepath", "doc.text.magnifyingglass", "cylinder.split.1x2", "timer",
        "inset.filled.circle", "pause.circle.fill"]
    let configurations: [(Font?, Image.Scale)] = [(nil, .medium)]
    record(r, names, configurations)
}
