// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_violet_birch_meadow(_ r: Recorder) {
    func values(_ f: UIGraphicsImageRendererFormat) -> [String: Any] {
        ["scale": f.scale, "opaque": f.opaque, "range": f.preferredRange.rawValue,
         "extended": f.prefersExtendedRange, "hdr": f.supportsHighDynamicRange, "bounds": f.bounds]
    }
    let f = UIGraphicsImageRendererFormat()
    f.scale = 1
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    let copy = f.copy() as! UIGraphicsImageRendererFormat
    r.record("copy", values(copy))
    r.record("equality", [f === copy, f == copy])
    f.scale = 2
    f.opaque = true
    r.record("original", values(f))
    let first = renderer.format as! UIGraphicsImageRendererFormat
    let second = renderer.format as! UIGraphicsImageRendererFormat
    r.record("renderer", values(first))
    r.record("identity", first === second)
    first.scale = 3
    let im = renderer.image { c in
        r.record("context", values(c.format as! UIGraphicsImageRendererFormat))
        r.record("relations", [c.format === second, c.format == second])
    }
    r.record("image", im.scale)
}
