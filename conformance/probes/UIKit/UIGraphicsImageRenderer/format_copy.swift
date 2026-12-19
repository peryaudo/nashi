// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_format_copy(_ r: Recorder) {
    func rectValues(_ rect: CGRect) -> [Double] {
        [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].map { Double($0) }
    }

    func values(_ f: UIGraphicsImageRendererFormat) -> [String: Any] {
        ["scale": Double(f.scale), "opaque": f.opaque, "range": f.preferredRange.rawValue,
         "extended": f.prefersExtendedRange, "hdr": f.supportsHighDynamicRange, "bounds": rectValues(f.bounds)]
    }
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    let copy = f.copy() as! UIGraphicsImageRendererFormat
    r.record("copy", values(copy))
    r.record("equality", [f === copy, f == copy])
    f.scale = 3
    f.opaque = true
    r.record("original", values(f))
    let opaqueCopy = f.copy() as! UIGraphicsImageRendererFormat
    r.record("opaqueCopy", values(opaqueCopy))
    r.record("opaqueEquality", [f === opaqueCopy, f == opaqueCopy])
    let first = renderer.format as! UIGraphicsImageRendererFormat
    let second = renderer.format as! UIGraphicsImageRendererFormat
    r.record("renderer", values(first))
    let rendererCopy = first.copy() as! UIGraphicsImageRendererFormat
    r.record("rendererCopy", values(rendererCopy))
    r.record("rendererCopyEquality", [first === rendererCopy, first == rendererCopy])
    r.record("identity", first === second)
    first.scale = 4
    let im = renderer.image { c in
        r.record("context", values(c.format as! UIGraphicsImageRendererFormat))
        r.record("relations", [c.format === second, c.format == second])
    }
    r.record("image", Double(im.scale))
}
