// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_view_preferred_text_style_category(_ r: Recorder) {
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

    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    let v = UIImageView(image: sym("trash"))
    window.addSubview(v)
    v.traitOverrides.preferredContentSizeCategory = .large
    v.preferredSymbolConfiguration = UIImage.SymbolConfiguration(textStyle: .body)
    v.updateTraitsIfNeeded()
    r.record("large", sizes(v))
    v.traitOverrides.preferredContentSizeCategory = .accessibilityExtraExtraLarge
    v.updateTraitsIfNeeded()
    r.record("accessibility", sizes(v))
    r.record("imageSize", size(v.image!.size))
}
