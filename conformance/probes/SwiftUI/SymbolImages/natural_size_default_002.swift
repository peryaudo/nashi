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
func probe_SwiftUI_SymbolImages_natural_size_default_002(_ r: Recorder) {
    let names: [String] = [
        "gauge.with.dots.needle.33percent", "gearshape.2", "globe.europe.africa", "gobackward",
        "hand.draw", "hand.raised", "hand.raised.slash", "hand.tap",
        "hand.thumbsdown", "hand.thumbsup", "hand.wave", "hifispeaker",
        "icloud", "icloud.and.arrow.up", "infinity", "internaldrive",
        "key.horizontal", "key.icloud", "keyboard", "laptopcomputer.and.iphone",
        "leaf", "list.bullet.rectangle", "list.bullet.rectangle.portrait", "mail",
        "mappin.and.ellipse", "minus", "note.text", "party.popper",
        "pencil.and.list.clipboard", "pencil.slash", "person.2.circle", "person.3.sequence",
        "person.crop.circle.badge.plus", "phone", "pin.slash", "play.rectangle",
        "plus.bubble", "poweroutlet.type.b", "qrcode.viewfinder", "questionmark.folder",
        "rectangle.compress.vertical", "rectangle.expand.vertical", "rectangle.portrait.and.arrow.forward", "rectangle.split.2x1",
        "rectangle.stack", "rectangle.stack.badge.minus", "shield", "shield.checkerboard",
        "shuffle", "sidebar.right", "slowmo", "smiley",
        "sparkle.magnifyingglass", "speaker.wave.2", "speaker.wave.3", "square.on.square",
        "square.on.square.dashed", "storefront", "suitcase", "sun.min",
        "sunrise", "sunset", "tablecells", "text.alignleft",
        "text.badge.checkmark", "text.badge.minus", "text.document", "text.page",
        "textformat", "textformat.size", "timer", "tray.and.arrow.up",
        "wand.and.sparkles", "waveform.path", "xmark.bin", "zzz",
        "key", "scope", "book", "play",
        "questionmark.app", "scroll", "arrow.2.circlepath", "gift",
        "pause", "globe.americas", "chart.bar.xaxis", "crown",
        "translate", "arrow.up.to.line", "arrowtriangle.down.circle", "bold",
        "bolt", "checkmark.square", "clock.arrow.2.circlepath", "doc.badge.arrow.up",
        "film", "minus.square", "plusminus", "qrcode",
        "rectangle", "signature", "arrow.up.arrow.down.circle", "arrowshape.down.circle",
        "bubble.left", "c.circle", "crop", "flame",
        "hammer", "list.dash.header.rectangle", "newspaper", "person.text.rectangle",
        "photo.stack", "play.tv", "rectangle.grid.3x2", "rectangle.on.rectangle",
        "square.grid.3x3", "square.stack.3d.up", "star.circle", "ant",
        "apps.iphone", "arrow.2.circlepath.circle", "arrow.clockwise.icloud", "arrow.down.and.line.horizontal.and.arrow.up",
        "arrow.triangle.2.circlepath.icloud", "arrow.turn.down.left", "arrow.up.and.down.text.horizontal", "arrow.up.and.line.horizontal.and.arrow.down"]
    let configurations: [(Font?, Image.Scale)] = [(nil, .medium)]
    record(r, names, configurations)
}
