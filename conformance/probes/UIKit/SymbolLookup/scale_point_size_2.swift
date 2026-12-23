// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_scale_point_size_2(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func compact(_ image: UIImage?) -> [Any] {
        guard let i = image else { return [] }
        let a = i.alignmentRectInsets
        var values: [Any] = [num(i.size.width), num(i.size.height), num(a.top), num(a.left), num(a.bottom), num(a.right)]
        if let b = i.baselineOffsetFromBottom { values.append(num(b)) }
        return values
    }
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    let names = ["bell.badge", "person.fill", "gearshape", "magnifyingglass"]
    let points: [CGFloat] = [11, 13, 20, 34, 100]
    let scales: [UIImage.SymbolScale] = [.`default`, .unspecified, .small, .large]
    for name in names {
        var out: [String: Any] = [:]
        for p in points {
            for s in scales {
                out["\(Int(p))_\(s.rawValue)"] = compact(sym(name, UIImage.SymbolConfiguration(pointSize: p, weight: .regular, scale: s)))
            }
        }
        r.record(name, out)
    }
}
