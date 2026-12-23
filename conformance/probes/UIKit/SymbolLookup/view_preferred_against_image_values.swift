// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_view_preferred_against_image_values(_ r: Recorder) {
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

    let v = UIImageView(image: sym("circle", UIImage.SymbolConfiguration(pointSize: 20)))
    v.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 60)
    r.record("samePointSize", sizes(v))
    v.preferredSymbolConfiguration = UIImage.SymbolConfiguration(scale: .large)
    r.record("scaleOnly", sizes(v))
    v.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 60, weight: .bold, scale: .small)
    r.record("all", sizes(v))
    r.record("imageSize", size(v.image!.size))
    let w = UIImageView(image: sym("circle", UIImage.SymbolConfiguration(scale: .small)))
    w.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 34)
    r.record("pointOverScale", sizes(w))
}
