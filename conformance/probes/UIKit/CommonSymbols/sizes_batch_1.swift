// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

// Size, alignment rect insets and baseline of each name over the closed domain of
// docs/spec/UIKit/SymbolLookup.md. A value is one string for a name and a part; its entries are
// joined by ",", each "width height top left bottom right baseline" in whole pixels of scale 3.
@MainActor
func probe_UIKit_CommonSymbols_sizes_batch_1(_ r: Recorder) {
    func pixels(_ x: CGFloat) -> String { x.isFinite ? String(Int((x * 3).rounded())) : String(describing: x) }
    func entry(_ name: String, _ configuration: UIImage.SymbolConfiguration) -> String {
        guard let i = UIImage(systemName: name, withConfiguration: configuration) else { return "nil" }
        let a = i.alignmentRectInsets
        let values = [i.size.width, i.size.height, a.top, a.left, a.bottom, a.right].map(pixels)
        let baseline = i.baselineOffsetFromBottom.map(pixels) ?? "-"
        return (values + [baseline]).joined(separator: " ")
    }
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
        "doc.on.clipboard.fill", "document", "document.badge.plus", "document.fill",
        "document.on.document.fill", "dog", "dollarsign", "dollarsign.circle",
        "drop", "dumbbell.fill", "ear", "envelope.badge.fill",
        "envelope.fill", "envelope.open.fill", "eraser", "eurosign",
        "exclamationmark", "exclamationmark.icloud", "exclamationmark.octagon.fill", "eye.fill",
        "eye.slash.fill", "eyedropper", "eyeglasses", "face.smiling.fill",
        "fan", "ferry.fill", "figure", "figure.roll",
        "figure.run", "figure.stand", "figure.walk", "flag.checkered",
        "folder.fill.badge.plus", "football", "forward", "fuelpump.fill",
        "gamecontroller", "gamecontroller.fill", "giftcard", "giftcard.fill",
        "gobackward.30", "gobackward.5"]
    let weights: [UIImage.SymbolWeight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    let scales: [UIImage.SymbolScale] = [.small, .medium, .large]
    let stylePoints: [CGFloat] = [11, 12, 13, 15, 16, 20, 22, 28, 34]
    let styleWeights: [UIImage.SymbolWeight] = [.regular, .semibold, .bold]
    // The four parts, each with its configurations in the order of the memo's table.
    var parts: [(String, [UIImage.SymbolConfiguration])] = []
    for size in [17, 100] as [CGFloat] {
        var configurations: [UIImage.SymbolConfiguration] = []
        for w in weights {
            for s in scales { configurations.append(UIImage.SymbolConfiguration(pointSize: size, weight: w, scale: s)) }
        }
        parts.append(("point_\(Int(size))", configurations))
    }
    var styles: [UIImage.SymbolConfiguration] = []
    for p in stylePoints {
        for w in styleWeights {
            for s in scales { styles.append(UIImage.SymbolConfiguration(pointSize: p, weight: w, scale: s)) }
        }
    }
    parts.append(("style_sizes", styles))
    parts.append(("integer_point", (8...100).map { UIImage.SymbolConfiguration(pointSize: CGFloat($0)) }))
    for name in names {
        autoreleasepool {
            for (part, configurations) in parts {
                r.record("\(part) \(name)", configurations.map { entry(name, $0) }.joined(separator: ","))
            }
        }
    }
}
