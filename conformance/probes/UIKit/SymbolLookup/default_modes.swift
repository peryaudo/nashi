// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_default_modes(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    for name in ["trash", "circle", "checkmark.circle.fill"] {
        let i = sym(name)!
        let c = i.capInsets
        let cap: [Any] = [num(c.top), num(c.left), num(c.bottom), num(c.right)]
        r.record(name, ["mode": i.renderingMode.rawValue, "orientation": i.imageOrientation.rawValue, "cap": cap,
                        "animated": i.images != nil, "duration": i.duration, "resizing": i.resizingMode.rawValue,
                        "hdr": i.isHighDynamicRange] as [String: Any])
    }
}
