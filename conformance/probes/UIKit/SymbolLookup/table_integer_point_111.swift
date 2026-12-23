// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_table_integer_point_111(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func row(_ image: UIImage?) -> [Any] {
        guard let i = image else { return [] }
        let a = i.alignmentRectInsets
        var values: [Any] = [num(i.size.width), num(i.size.height), num(a.top), num(a.left), num(a.bottom), num(a.right)]
        if let b = i.baselineOffsetFromBottom { values.append(num(b)) }
        return values
    }
    let names: [String] = [
        "person.circle.fill", "person.crop.circle.badge.xmark.fill", "person.crop.circle.fill", "person.fill.and.arrow.left.and.arrow.right",
        "person.fill.checkmark"]
    for name in names {
        var rows: [[Any]] = []
        for p in 8...100 {
            let c = UIImage.SymbolConfiguration(pointSize: CGFloat(p))
            rows.append(row(UIImage(systemName: name, withConfiguration: c)))
        }
        r.record(name, rows)
    }
}
