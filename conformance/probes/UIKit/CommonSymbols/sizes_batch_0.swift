// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

// Size, alignment rect insets and baseline of each name over the closed domain of
// docs/spec/UIKit/SymbolLookup.md. A value is one string for a name and a part; its entries are
// joined by ",", each "width height top left bottom right baseline" in whole pixels of scale 3.
@MainActor
func probe_UIKit_CommonSymbols_sizes_batch_0(_ r: Recorder) {
    func pixels(_ x: CGFloat) -> String { x.isFinite ? String(Int((x * 3).rounded())) : String(describing: x) }
    func entry(_ name: String, _ configuration: UIImage.SymbolConfiguration) -> String {
        guard let i = UIImage(systemName: name, withConfiguration: configuration) else { return "nil" }
        let a = i.alignmentRectInsets
        let values = [i.size.width, i.size.height, a.top, a.left, a.bottom, a.right].map(pixels)
        let baseline = i.baselineOffsetFromBottom.map(pixels) ?? "-"
        return (values + [baseline]).joined(separator: " ")
    }
    let names: [String] = [
        "abc", "accessibility", "airplane", "airplane.arrival",
        "airplane.departure", "airpods", "alarm", "alarm.fill",
        "alt", "app", "appletv", "arrow.down.left",
        "arrow.left.and.right", "arrow.left.circle", "arrow.left.circle.fill", "arrow.right.circle",
        "arrow.right.circle.fill", "arrow.triangle.branch", "arrow.triangle.merge", "arrow.triangle.turn.up.right.diamond.fill",
        "arrow.up.and.down", "arrow.up.doc", "arrow.up.left", "arrowshape.left",
        "arrowshape.right", "arrowshape.turn.up.right", "arrowshape.turn.up.right.fill", "asterisk",
        "backward", "backward.fill", "bag", "bag.fill",
        "bandage", "banknote", "barcode", "barcode.viewfinder",
        "baseball", "basket", "basket.fill", "basketball",
        "basketball.fill", "battery.0percent", "battery.25percent", "battery.50percent",
        "battery.75percent", "bed.double", "bed.double.fill", "bicycle",
        "bolt.slash", "bolt.slash.fill", "book.closed.fill", "book.fill",
        "brain.head.profile", "briefcase.fill", "bubble", "bubble.fill",
        "building", "building.fill", "bus", "bus.fill",
        "calendar.badge.checkmark", "calendar.badge.minus", "camera.rotate", "camera.rotate.fill",
        "camera.viewfinder", "captions.bubble.fill", "car", "car.fill",
        "cart", "cart.badge.minus", "cart.badge.plus", "cart.fill",
        "case", "cat", "character.cursor.ibeam", "chart.pie",
        "chart.xyaxis.line", "checklist"]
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
