// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_default_matches_configuration(_ r: Recorder) {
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
    for name in ["trash", "circle"] {
        let base = sym(name)!
        let candidates: [(String, UIImage.SymbolConfiguration)] = [
            ("point17", UIImage.SymbolConfiguration(pointSize: 17)), ("point16", UIImage.SymbolConfiguration(pointSize: 16)), ("point20", UIImage.SymbolConfiguration(pointSize: 20)),
            ("body", UIImage.SymbolConfiguration(textStyle: .body)), ("small", UIImage.SymbolConfiguration(scale: .small)), ("medium", UIImage.SymbolConfiguration(scale: .medium)),
            ("large", UIImage.SymbolConfiguration(scale: .large)), ("scaleDefault", UIImage.SymbolConfiguration(scale: .`default`)),
            ("regular", UIImage.SymbolConfiguration(weight: .regular)), ("weightUnspecified", UIImage.SymbolConfiguration(weight: .unspecified))]
        var out: [String: Any] = ["default": row(base)]
        for (label, c) in candidates {
            let image = sym(name, c)!
            out[label] = [size(image.size), image == base] as [Any]
        }
        r.record(name, out)
    }
}
