// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_font_system_regular(_ r: Recorder) {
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
    let font = UIFont.systemFont(ofSize: 23, weight: .regular)
    let fromFont = UIImage.SymbolConfiguration(font: font)
    let fromValues = UIImage.SymbolConfiguration(pointSize: 23, weight: .regular)
    r.record("equal", fromFont == fromValues)
    r.record("isEqual", fromFont.isEqual(to: fromValues))
    for name in ["trash", "circle", "chevron.right"] {
        r.record(name, [compact(sym(name, fromFont)), compact(sym(name, fromValues))])
    }
}
