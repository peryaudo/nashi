// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_default_backing(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func size(_ s: CGSize) -> [Any] { [num(s.width), num(s.height)] }
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    for name in ["trash", "circle", "chevron.right", "bell.badge", "ellipsis"] {
        let i = sym(name)!
        let pixels: [Any] = i.cgImage.map { [$0.width, $0.height] } ?? []
        r.record(name, ["pixels": pixels, "ciImage": i.ciImage != nil, "scale": num(i.scale), "size": size(i.size)] as [String: Any])
    }
}
