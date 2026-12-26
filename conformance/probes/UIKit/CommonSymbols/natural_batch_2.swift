// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Sizes {
    var values: [Int: CGSize] = [:]
}

private struct Item {
    let id: Int
    let name: String
    let font: Font
    let scale: Image.Scale
}

// The natural size of each resizable symbol: its size when neither axis is offered one.
@MainActor
private func measure(_ items: [Item]) -> [Int: CGSize] {
    let sizes = Sizes()
    let host = UIHostingController(rootView: ZStack {
        ForEach(items, id: \.id) { item in
            Image(systemName: item.name)
                .resizable()
                .background(GeometryReader { proxy in
                    let _ = (sizes.values[item.id] = proxy.size)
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
    // Driven in short turns, so that a probe of many names ends in time.
    var turns = 0
    repeat {
        ProbeRunLoop.run(for: 0.005)
        window.layoutIfNeeded()
        turns += 1
    } while sizes.values.count < items.count && turns < 10
    return sizes.values
}

// Natural sizes of each name over the closed domain of docs/spec/UIKit/SymbolLookup.md. A value is
// one string for a name and a part; its entries are joined by ",", each "width height" in whole
// pixels of scale 3, "-" where no size was reported.
@MainActor
func probe_UIKit_CommonSymbols_natural_batch_2(_ r: Recorder) {
    let names: [String] = [
        "checkmark.bubble", "checkmark.shield.fill", "chevron.compact.down", "chevron.down.circle.fill",
        "chevron.left.circle", "chevron.left.circle.fill", "chevron.right.circle", "chevron.right.circle.fill",
        "clear", "clipboard", "clipboard.fill", "cloud.bolt.fill",
        "cloud.bolt.rain.fill", "cloud.fill", "cloud.fog.fill", "cloud.rain",
        "cloud.rain.fill", "cloud.snow", "cloud.snow.fill", "cloud.sun.fill",
        "command", "control", "cpu", "creditcard",
        "creditcard.fill", "crop.rotate", "cross.case", "cross.case.fill",
        "crown.fill", "cube.box.fill", "cup.and.saucer", "decrease.indent",
        "desktopcomputer", "dial.max", "display", "doc.fill",
        "doc.on.clipboard.fill", "document", "document.badge.plus"]
    let weights: [Font.Weight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    let scales: [Image.Scale] = [.small, .medium, .large]
    // The four parts, each with its configurations in the order of the UIKit size probes.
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
        autoreleasepool {
            var items: [Item] = []
            for (_, configurations) in parts {
                for (font, scale) in configurations {
                    items.append(Item(id: items.count, name: name, font: font, scale: scale))
                }
            }
            let found = measure(items)
            var start = 0
            for (part, configurations) in parts {
                let entries = (start..<(start + configurations.count)).map { index -> String in
                    guard let size = found[index] else { return "-" }
                    return "\(Int((size.width * 3).rounded())) \(Int((size.height * 3).rounded()))"
                }
                r.record("\(part) \(name)", entries.joined(separator: ","))
                start += configurations.count
            }
        }
    }
}
