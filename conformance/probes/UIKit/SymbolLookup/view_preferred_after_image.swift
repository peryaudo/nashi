// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_view_preferred_after_image(_ r: Recorder) {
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

    let image = sym("trash")!
    let v = UIImageView(image: image)
    r.record("before", sizes(v))
    v.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 41)
    r.record("after", sizes(v))
    v.sizeToFit()
    r.record("fitted", sizes(v))
    r.record("imageSize", size(v.image!.size))
    r.record("sameImage", v.image === image)
}
