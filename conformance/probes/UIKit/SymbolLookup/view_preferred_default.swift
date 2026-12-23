// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_view_preferred_default(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func size(_ s: CGSize) -> [Any] { [num(s.width), num(s.height)] }
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    func sizes(_ v: UIImageView) -> [Any] {
        let i = v.intrinsicContentSize
        let f = v.sizeThatFits(CGSize(width: 10, height: 10))
        return [size(i), size(f), size(v.frame.size)]
    }

    let v = UIImageView(image: sym("trash"))
    r.record("nil", v.preferredSymbolConfiguration == nil)
    let c = UIImage.SymbolConfiguration(pointSize: 41)
    v.preferredSymbolConfiguration = c
    r.record("identical", v.preferredSymbolConfiguration === c)
    r.record("equal", v.preferredSymbolConfiguration == c)
    v.preferredSymbolConfiguration = nil
    r.record("cleared", v.preferredSymbolConfiguration == nil)
}
