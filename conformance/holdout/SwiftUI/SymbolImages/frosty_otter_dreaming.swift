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
func probe_SwiftUI_SymbolImages_frosty_otter_dreaming(_ r: Recorder) {
    let names: [String] = [
        "gearshape.arrow.trianglehead.2.clockwise.rotate.90", "info.circle.fill", "rectangle.portrait.on.rectangle.portrait.angled.fill", "person.badge.plus",
        "arrow.down.to.line", "chevron.compact.up", "sun.min", "doc.viewfinder",
        "books.vertical.fill", "wrench.and.screwdriver.fill", "questionmark.circle"]
    // Point sizes 17 and 100 under the nine weights and three scales, without those of the other sets.
    let weights: [Font.Weight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    var every: [(Font?, Image.Scale)] = []
    for size in [17, 100] {
        for weight in weights {
            for scale in [Image.Scale.small, .medium, .large] {
                if size == 17 && (weight == .regular || weight == .semibold || weight == .bold) { continue }
                if size == 100 && weight == .regular && scale == .medium { continue }
                every.append((.system(size: CGFloat(size), weight: weight), scale))
            }
        }
    }
    let configurations = stride(from: 2, to: every.count, by: 3).map { every[$0] }
    record(r, names, configurations)
}
