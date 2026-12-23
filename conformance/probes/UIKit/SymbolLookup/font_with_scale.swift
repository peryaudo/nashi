// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_font_with_scale(_ r: Recorder) {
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
    let font = UIFont.systemFont(ofSize: 28)
    let scales: [UIImage.SymbolScale] = [.small, .medium, .large]
    for s in scales {
        let c = UIImage.SymbolConfiguration(font: font, scale: s)
        let same = UIImage.SymbolConfiguration(pointSize: 28, weight: .regular, scale: s)
        r.record(String(s.rawValue), [c == same, compact(sym("trash", c)), compact(sym("trash", same))] as [Any])
    }
}
