// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_with_configuration_replaces(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func size(_ s: CGSize) -> [Any] { [num(s.width), num(s.height)] }
    func row(_ image: UIImage?) -> Any {
        guard let i = image else { return "nil" }
        let a = i.alignmentRectInsets
        let baseline: [Any] = i.baselineOffsetFromBottom.map { [num($0)] } ?? []
        let insets: [Any] = [num(a.top), num(a.left), num(a.bottom), num(a.right)]
        let values: [String: Any] = ["size": size(i.size), "scale": num(i.scale), "insets": insets,
                                     "baseline": baseline, "symbol": i.isSymbolImage]
        return values
    }
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    let c = UIImage.SymbolConfiguration(pointSize: 34, weight: .bold)
    let image = sym("trash", UIImage.SymbolConfiguration(scale: .small))!
    let replaced = image.withConfiguration(c)
    r.record("image", row(replaced))
    r.record("equalsLookup", replaced == sym("trash", c))
    r.record("equalsApplied", replaced == image.applyingSymbolConfiguration(c))
    r.record("configuration", replaced.symbolConfiguration == c)
    r.record("receiver", row(image))
}
