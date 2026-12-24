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
func probe_SwiftUI_SymbolImages_natural_size_default_003(_ r: Recorder) {
    let names: [String] = [
        "arrow.up.bin", "arrow.up.document", "arrow.up.forward.square", "arrow.up.left.and.down.right.and.arrow.up.right.and.down.left",
        "arrowshape.down", "arrowshape.turn.up.left.circle", "birthday.cake", "briefcase",
        "bubbles.and.sparkles", "building.2.crop.circle", "camera.circle", "camera.macro",
        "checkmark.diamond", "chevron.down.2", "chevron.left.forwardslash.chevron.right", "circle.hexagongrid",
        "clock.badge", "cloud.bolt", "code.on.square", "diamond",
        "doc.viewfinder", "document.badge.gearshape", "ellipsis.bubble", "figure.climbing",
        "figure.wave", "filemenu.and.selection", "folder.badge.gearshape", "gauge.with.dots.needle.bottom.100percent",
        "gearshape.arrow.trianglehead.2.clockwise.rotate.90", "goforward", "hare", "inset.filled.circle",
        "italic", "lightbulb", "line.horizontal.3.decrease.circle", "link.badge.plus",
        "list.bullet.indent", "list.clipboard", "mail.stack", "multiply",
        "multiply.circle", "music.note", "paperclip", "person.2.slash",
        "person.2.wave.2", "person.crop.circle.badge.checkmark", "person.crop.rectangle.stack", "person.slash",
        "plus.square", "point.3.filled.connected.trianglepath.dotted", "rectangle.and.pencil.and.ellipsis", "rectangle.and.text.magnifyingglass",
        "rectangle.grid.1x2", "rectangle.leftthird.inset.filled", "scanner", "shield.checkered",
        "shield.lefthalf.filled", "shield.slash", "slash.circle", "stop.circle",
        "strikethrough", "switch.2", "terminal", "text.append",
        "text.below.photo", "text.book.closed", "text.cursor", "text.magnifyingglass",
        "text.pad.header", "text.viewfinder", "textformat.subscript", "textformat.superscript",
        "trash.circle", "trash.slash", "xmark.shield", "xmark.square",
        "checkmark.circle.fill", "exclamationmark.triangle.fill", "play.fill", "star.fill",
        "xmark.circle.fill", "plus.circle.fill", "minus.circle.fill", "pause.fill",
        "lock.fill", "checkmark.seal.fill", "heart.fill", "trash.fill",
        "bell.fill", "circle.fill", "bookmark.fill", "checkmark.square.fill",
        "folder.fill", "person.badge.key.fill", "person.fill.badge.plus", "bird.fill",
        "forward.end.fill", "mic.fill", "paperplane.fill", "arrowshape.turn.up.left.fill",
        "cup.and.saucer.fill", "icloud.and.arrow.down.fill", "icloud.fill", "photo.fill",
        "repeat.1.circle.fill", "square.grid.2x2.fill", "sun.max.fill", "app.badge.fill",
        "bell.badge.fill", "books.vertical.fill", "camera.fill", "chart.bar.fill",
        "delete.left.fill", "drop.fill", "exclamationmark.circle.fill", "externaldrive.fill.badge.icloud",
        "flame.fill", "info.circle.fill", "ladybug.fill", "mountain.2.fill",
        "pause.circle.fill", "person.2.fill", "person.fill", "photo.on.rectangle.angled.fill",
        "pin.fill", "play.circle.fill", "poweroutlet.type.b.fill", "video.fill"]
    let configurations: [(Font?, Image.Scale)] = [(nil, .medium)]
    record(r, names, configurations)
}
