// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

// The natural size of one resizable symbol: what it takes of an offer on neither axis. No window is
// used, so that a probe of many names ends in time.
@MainActor
private func natural(_ name: String, _ font: Font, _ scale: Image.Scale) -> CGSize {
    let view = Image(systemName: name)
        .resizable()
        .font(font)
        .imageScale(scale)
        .fixedSize()
    return UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: 1000, height: 1000))
}

// Natural sizes of each name over the closed domain of docs/spec/UIKit/SymbolLookup.md. A value is
// one string for a name and a part; its entries are joined by ",", each "width height" in whole
// pixels of scale 3.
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
    for name in names {
        for (part, configurations) in parts {
            let entries = configurations.map { font, scale -> String in
                autoreleasepool {
                    let size = natural(name, font, scale)
                    return "\(Int((size.width * 3).rounded())) \(Int((size.height * 3).rounded()))"
                }
            }
            r.record("\(part) \(name)", entries.joined(separator: ","))
        }
    }
}
