// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_lookup_plain_configuration(_ r: Recorder) {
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
    let plain = UIImage.Configuration(traitCollection: UITraitCollection(userInterfaceStyle: .dark))
    let a = UIImage(systemName: "trash", withConfiguration: plain)!
    r.record("image", row(a))
    r.record("symbolClass", a.configuration is UIImage.SymbolConfiguration)
    r.record("symbolUnspecified", a.symbolConfiguration == .unspecified)
    r.record("style", a.configuration?.traitCollection?.userInterfaceStyle.rawValue ?? -9)
}
