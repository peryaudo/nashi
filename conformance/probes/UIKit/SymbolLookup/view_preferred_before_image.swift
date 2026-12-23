// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_view_preferred_before_image(_ r: Recorder) {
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

    let v = UIImageView()
    v.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 34, weight: .bold, scale: .large)
    r.record("empty", sizes(v))
    v.image = sym("circle")
    r.record("assigned", sizes(v))
    r.record("imageSize", size(v.image!.size))
    r.record("imageConfigurationUnchanged", v.image!.symbolConfiguration == .unspecified)
    let built = UIImageView(frame: .zero)
    built.image = sym("circle")
    r.record("unconfigured", sizes(built))
}
