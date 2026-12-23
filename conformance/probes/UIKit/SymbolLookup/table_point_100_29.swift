// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_table_point_100_29(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func row(_ image: UIImage?) -> [Any] {
        guard let i = image else { return [] }
        let a = i.alignmentRectInsets
        var values: [Any] = [num(i.size.width), num(i.size.height), num(a.top), num(a.left), num(a.bottom), num(a.right)]
        if let b = i.baselineOffsetFromBottom { values.append(num(b)) }
        return values
    }
    let names: [String] = [
        "bolt.fill", "bolt.trianglebadge.exclamationmark.fill", "bubble.right.fill", "checkmark.rectangle.fill",
        "chevron.up.circle.fill", "circlebadge.fill", "clear.fill", "clock.fill",
        "doc.text.fill", "dollarsign.circle.fill", "ellipsis.circle.fill", "exclamationmark.bubble.fill",
        "exclamationmark.shield.fill", "flag.fill", "flask.fill", "forward.fill",
        "gearshape.fill", "globe.americas.fill"]
    let weights: [UIImage.SymbolWeight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    let scales: [UIImage.SymbolScale] = [.small, .medium, .large]
    for name in names {
        var rows: [[Any]] = []
        for w in weights {
            for s in scales {
                let c = UIImage.SymbolConfiguration(pointSize: 100, weight: w, scale: s)
                rows.append(row(UIImage(systemName: name, withConfiguration: c)))
            }
        }
        r.record(name, rows)
    }
}
