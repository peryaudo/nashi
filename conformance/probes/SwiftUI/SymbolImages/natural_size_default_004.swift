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
func probe_SwiftUI_SymbolImages_natural_size_default_004(_ r: Recorder) {
    let names: [String] = [
        "xmark.octagon.fill", "1.circle.fill", "2.circle.fill", "3.circle.fill",
        "arrow.up.circle.fill", "arrowshape.turn.up.left.circle.fill", "arrowtriangle.down.fill", "arrowtriangle.up.fill",
        "backward.end.fill", "battery.100", "bolt.fill", "bolt.trianglebadge.exclamationmark.fill",
        "bubble.right.fill", "checkmark.rectangle.fill", "chevron.up.circle.fill", "circlebadge.fill",
        "clear.fill", "clock.fill", "doc.text.fill", "dollarsign.circle.fill",
        "ellipsis.circle.fill", "exclamationmark.bubble.fill", "exclamationmark.shield.fill", "flag.fill",
        "flask.fill", "forward.fill", "gearshape.fill", "globe.americas.fill",
        "hand.tap.fill", "hand.wave.fill", "hands.sparkles.fill", "hourglass.bottomhalf.fill",
        "hourglass.tophalf.fill", "icloud.and.arrow.up.fill", "key.fill", "keyboard.fill",
        "lightbulb.max.fill", "lock.slash.fill", "minus.square.fill", "moon.fill",
        "multiply.circle.fill", "paintpalette.fill", "person.3.fill", "person.circle.fill",
        "person.crop.circle.badge.xmark.fill", "person.crop.circle.fill", "person.fill.and.arrow.left.and.arrow.right", "person.fill.checkmark",
        "person.fill.viewfinder", "photo.badge.exclamationmark.fill", "photo.stack.fill", "play.rectangle.fill",
        "plus.message.fill", "plus.square.fill", "questionmark.circle.fill", "quote.bubble.fill",
        "rectangle.grid.2x2.fill", "rectangle.stack.badge.person.crop.fill", "rectangle.stack.fill", "speaker.slash.fill",
        "speaker.wave.2.fill", "square.and.arrow.down.fill", "square.and.arrow.up.fill", "square.stack.3d.up.fill",
        "square.stack.fill", "stop.fill", "sun.min.fill", "tray.fill",
        "triangle.fill", "wrench.adjustable.fill", "wrench.and.screwdriver.fill", "xmark.bin.fill",
        "battery.100percent", "cellularbars", "house.fill", "internaldrive.fill",
        "circle.grid.2x2.fill", "doc.on.doc.fill", "rectangle.portrait.on.rectangle.portrait.angled.fill", "archivebox.fill",
        "arrow.down.circle.fill", "arrow.triangle.2.circlepath.icloud.fill", "banknote.fill", "bubble.left.fill",
        "chart.pie.fill", "checkmark.icloud.fill", "doc.plaintext.fill", "envelope.circle.fill",
        "exclamationmark.icloud.fill", "externaldrive.fill", "face.smiling.inverse", "gearshape.2.fill",
        "graduationcap.fill", "hand.draw.fill", "hand.point.up.braille.fill", "hand.point.up.left.fill",
        "hand.raised.fill", "hare.fill", "icloud.slash.fill", "inset.filled.leadinghalf.rectangle",
        "line.3.horizontal.decrease.circle.fill", "line.horizontal.3.decrease.circle.fill", "link.circle.fill", "list.bullet.rectangle.fill",
        "list.clipboard.fill", "lock.circle.fill", "moon.zzz.fill", "person.crop.rectangle.stack.fill",
        "photo.badge.plus.fill", "plusminus.circle.fill", "repeat.circle.fill", "square.and.arrow.up.circle.fill",
        "square.and.line.vertical.and.square.fill", "square.grid.3x3.fill", "square.text.square.fill", "text.bubble.fill",
        "text.page.fill", "tree.fill", "wallet.fill"]
    let configurations: [(Font?, Image.Scale)] = [(nil, .medium)]
    record(r, names, configurations)
}
