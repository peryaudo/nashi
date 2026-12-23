// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_table_style_sizes_098(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func row(_ image: UIImage?) -> [Any] {
        guard let i = image else { return [] }
        let a = i.alignmentRectInsets
        var values: [Any] = [num(i.size.width), num(i.size.height), num(a.top), num(a.left), num(a.bottom), num(a.right)]
        if let b = i.baselineOffsetFromBottom { values.append(num(b)) }
        return values
    }
    let names: [String] = [
        "circle.grid.2x2.fill", "doc.on.doc.fill", "rectangle.portrait.on.rectangle.portrait.angled.fill", "archivebox.fill",
        "arrow.down.circle.fill", "arrow.triangle.2.circlepath.icloud.fill"]
    let points: [CGFloat] = [11, 12, 13, 15, 16, 20, 22, 28, 34]
    let weights: [UIImage.SymbolWeight] = [.regular, .semibold, .bold]
    let scales: [UIImage.SymbolScale] = [.small, .medium, .large]
    for name in names {
        var rows: [[Any]] = []
        for p in points {
            for w in weights {
                for s in scales {
                    let c = UIImage.SymbolConfiguration(pointSize: p, weight: w, scale: s)
                    rows.append(row(UIImage(systemName: name, withConfiguration: c)))
                }
            }
        }
        r.record(name, rows)
    }
}
