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
func probe_SwiftUI_SymbolImages_natural_size_default_001(_ r: Recorder) {
    let names: [String] = [
        "shippingbox", "square.and.arrow.down", "square.stack", "tag",
        "text.bubble", "wallet.pass", "wifi.slash", "arrow.backward",
        "arrow.counterclockwise", "arrow.down.to.line", "arrow.left.arrow.right", "arrow.left.arrow.right.circle",
        "arrow.up.circle", "badge.plus.radiowaves.right", "bell.badge", "book.closed",
        "character.bubble", "checkmark.seal", "checkmark.shield", "chevron.down.circle",
        "doc.text.magnifyingglass", "envelope", "face.smiling", "faceid",
        "highlighter", "house", "icloud.and.arrow.down", "icloud.slash",
        "laptopcomputer.and.arrow.down", "line.3.horizontal", "line.3.horizontal.decrease", "list.bullet.below.rectangle",
        "livephoto.slash", "lock.shield", "mic", "network.slash",
        "pencil.line", "person.badge.key", "person.crop.circle.badge.exclamationmark", "photo.badge.plus",
        "pip.enter", "play.circle", "record.circle", "rectangle.grid.2x2",
        "sidebar.left", "slider.horizontal.3", "speaker", "sun.max",
        "testtube.2", "textformat.abc", "tray.full", "trophy",
        "video", "video.slash", "wand.and.stars", "wifi",
        "wifi.exclamationmark.circle", "xmark.icloud", "1.circle", "2.circle",
        "3.circle", "5.arrow.trianglehead.clockwise", "5.arrow.trianglehead.counterclockwise", "antenna.radiowaves.left.and.right.slash",
        "applewatch", "applewatch.slash", "arrow.down.circle.dotted", "arrow.down.doc",
        "arrow.down.right", "arrow.down.right.and.arrow.up.left", "arrow.trianglehead.clockwise", "arrow.turn.down.right",
        "arrow.turn.up.left", "arrow.up.forward", "arrow.up.left.and.arrow.down.right", "arrow.up.right.circle",
        "arrow.up.right.square", "arrow.uturn.backward", "arrow.uturn.backward.circle", "arrow.uturn.down.circle",
        "arrow.uturn.forward", "arrow.uturn.right", "backward.end", "bell.and.waves.left.and.right",
        "book.pages", "bookmark.slash", "bubble.right", "calendar.badge.clock",
        "calendar.badge.plus", "camera.macro.circle", "character.book.closed", "chart.bar.yaxis",
        "chart.line.uptrend.xyaxis", "checklist.checked", "checklist.unchecked", "checkmark.icloud",
        "checkmark.rectangle", "chevron.backward.circle", "chevron.compact.up", "chevron.left.2",
        "chevron.right.2", "chevron.up.circle", "circle.lefthalf.filled", "circle.righthalf.filled",
        "circle.slash", "clock.arrow.trianglehead.counterclockwise.rotate.90", "cloud", "cloud.sun",
        "cube", "cylinder.split.1x2", "delete.left", "doc.badge.gearshape",
        "doc.badge.plus", "doc.plaintext", "doc.text.viewfinder", "doc.zipper",
        "ellipsis.curlybraces", "envelope.badge", "envelope.circle", "envelope.open",
        "exclamationmark.octagon", "externaldrive", "faxmachine", "figure.2.circle",
        "flag", "flask", "folder.badge.minus", "folder.badge.person.crop"]
    let configurations: [(Font?, Image.Scale)] = [(nil, .medium)]
    record(r, names, configurations)
}
