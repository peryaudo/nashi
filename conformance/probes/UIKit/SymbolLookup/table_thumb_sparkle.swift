// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_table_thumb_sparkle(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func row(_ image: UIImage?) -> [Any] {
        guard let i = image else { return [] }
        let a = i.alignmentRectInsets
        var values: [Any] = [num(i.size.width), num(i.size.height), num(a.top), num(a.left), num(a.bottom), num(a.right)]
        if let b = i.baselineOffsetFromBottom { values.append(num(b)) }
        return values
    }
    let names: [String] = [
        "sparkle", "arrow.clockwise.circle.fill", "text.justify.left", "hand.thumbsup.fill",
        "hand.thumbsdown.fill"]
    let points: [CGFloat] = [11, 12, 13, 15, 16, 20, 22, 28, 34]
    let styleWeights: [UIImage.SymbolWeight] = [.regular, .semibold, .bold]
    let weights: [UIImage.SymbolWeight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    let scales: [UIImage.SymbolScale] = [.small, .medium, .large]
    for name in names {
        for size in [17, 100] as [CGFloat] {
            var rows: [[Any]] = []
            for w in weights {
                for s in scales {
                    let c = UIImage.SymbolConfiguration(pointSize: size, weight: w, scale: s)
                    rows.append(row(UIImage(systemName: name, withConfiguration: c)))
                }
            }
            r.record("point_\(Int(size)) \(name)", rows)
        }
        var styleRows: [[Any]] = []
        for p in points {
            for w in styleWeights {
                for s in scales {
                    let c = UIImage.SymbolConfiguration(pointSize: p, weight: w, scale: s)
                    styleRows.append(row(UIImage(systemName: name, withConfiguration: c)))
                }
            }
        }
        r.record("style_sizes \(name)", styleRows)
        var integerRows: [[Any]] = []
        for p in 8...100 {
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            integerRows.append(row(UIImage(systemName: name, withConfiguration: c)))
        }
        r.record("integer_point \(name)", integerRows)
    }
}
