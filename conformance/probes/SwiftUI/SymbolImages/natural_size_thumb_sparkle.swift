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

@MainActor
func probe_SwiftUI_SymbolImages_natural_size_thumb_sparkle(_ r: Recorder) {
    let names: [String] = [
        "sparkle", "arrow.clockwise.circle.fill", "text.justify.left", "hand.thumbsup.fill",
        "hand.thumbsdown.fill"]
    let weights: [Font.Weight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    let scales: [Image.Scale] = [.small, .medium, .large]
    // The parts of the closed domain, each with its configurations in the order of the UIKit probe.
    var parts: [(String, [(Font, Image.Scale)])] = []
    for size in [17, 100] {
        var configurations: [(Font, Image.Scale)] = []
        for weight in weights {
            for scale in scales { configurations.append((.system(size: CGFloat(size), weight: weight), scale)) }
        }
        parts.append(("point_\(size)", configurations))
    }
    var styles: [(Font, Image.Scale)] = []
    for size in [11, 12, 13, 15, 16, 20, 22, 28, 34] {
        for weight in [Font.Weight.regular, .semibold, .bold] {
            for scale in scales { styles.append((.system(size: CGFloat(size), weight: weight), scale)) }
        }
    }
    parts.append(("style_sizes", styles))
    parts.append(("integer_point", (8...100).map { (Font.system(size: CGFloat($0), weight: .regular), .medium) }))
    // One host for each name keeps the number of views in one layout small.
    for name in names {
        var items: [Item] = []
        for (_, configurations) in parts {
            for (font, scale) in configurations {
                items.append(Item(id: items.count, name: name, font: font, scale: scale))
            }
        }
        let found = measure(items)
        r.record("sizeCount \(name)", found.count)
        var start = 0
        for (part, configurations) in parts {
            let row = (start..<(start + configurations.count)).compactMap { found[$0] }
            if row.count == configurations.count { r.record("\(part) \(name)", row, as: .geometry) }
            start += configurations.count
        }
    }
}
