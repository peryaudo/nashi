// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

// Size, alignment rect insets and baseline of each name over the closed domain of
// docs/spec/UIKit/SymbolLookup.md. A value is one string for a name and a part; its entries are
// joined by ",", each "width height top left bottom right baseline" in whole pixels of scale 3.
@MainActor
func probe_UIKit_CommonSymbols_sizes_batch_2(_ r: Recorder) {
    func pixels(_ x: CGFloat) -> String { x.isFinite ? String(Int((x * 3).rounded())) : String(describing: x) }
    func entry(_ name: String, _ configuration: UIImage.SymbolConfiguration) -> String {
        guard let i = UIImage(systemName: name, withConfiguration: configuration) else { return "nil" }
        let a = i.alignmentRectInsets
        let values = [i.size.width, i.size.height, a.top, a.left, a.bottom, a.right].map(pixels)
        let baseline = i.baselineOffsetFromBottom.map(pixels) ?? "-"
        return (values + [baseline]).joined(separator: " ")
    }
    let names: [String] = [
        "goforward.30", "goforward.5", "graduationcap", "greaterthan",
        "grid", "hammer.fill", "headphones", "hexagon",
        "hourglass", "humidity", "increase.indent", "info",
        "ipad", "iphone.radiowaves.left.and.right", "iphone.slash", "ladybug",
        "lane", "laptopcomputer", "leaf.fill", "lessthan",
        "lightbulb.fill", "lightbulb.slash", "line.horizontal.3", "list.bullet.clipboard",
        "list.number", "list.star", "list.triangle", "location",
        "location.north.fill", "location.slash", "lock.open.fill", "lock.shield.fill",
        "lock.slash", "mail.fill", "map", "map.fill",
        "mappin", "mappin.slash", "medal", "megaphone",
        "megaphone.fill", "memorychip", "message.fill", "mic.slash",
        "mic.slash.fill", "microphone", "minus.magnifyingglass", "moon.stars",
        "moon.stars.fill", "moon.zzz", "mountain.2", "movieclapper",
        "mug.fill", "music.note.list", "newspaper.fill", "nosign",
        "note", "option", "paintbrush", "paintbrush.fill",
        "paintbrush.pointed", "pawprint", "pawprint.fill", "pc",
        "pencil.and.outline", "pencil.and.ruler", "pencil.tip", "percent",
        "person.circle", "person.crop.square", "person.fill.xmark", "person.wave.2",
        "phone.badge.plus", "phone.down.fill", "phone.fill", "pill",
        "pill.fill", "pills"]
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
