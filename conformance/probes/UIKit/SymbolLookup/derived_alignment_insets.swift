// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_derived_alignment_insets(_ r: Recorder) {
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
    let c = UIImage.SymbolConfiguration(pointSize: 40)
    let image = sym("trash", c)!
    let result = image.withAlignmentRectInsets(UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4))
    r.record("image", row(result))
    r.record("configuration", result.symbolConfiguration == c)
    r.record("mode", result.renderingMode.rawValue)
    r.record("flips", result.flipsForRightToLeftLayoutDirection)
    r.record("equal", result == image)
}
