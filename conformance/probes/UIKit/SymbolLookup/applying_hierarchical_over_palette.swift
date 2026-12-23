// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_applying_hierarchical_over_palette(_ r: Recorder) {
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
    let first = UIImage.SymbolConfiguration(paletteColors: [.blue, .green])
    let second = UIImage.SymbolConfiguration(hierarchicalColor: .red)
    let result = first.applying(second)
    r.record("equalsFirst", result == first)
    r.record("equalsSecond", result == second)
    r.record("identicalFirst", result === first)
    r.record("identicalSecond", result === second)
    r.record("hierarchical", result == UIImage.SymbolConfiguration(hierarchicalColor: .red))
    r.record("image", row(sym("trash", result)))
}
