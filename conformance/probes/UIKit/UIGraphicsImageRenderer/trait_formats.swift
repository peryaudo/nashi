// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_trait_formats(_ r: Recorder) {
    func values(_ f: UIGraphicsImageRendererFormat) -> [String: Any] {
        ["scale": f.scale, "opaque": f.opaque, "range": f.preferredRange.rawValue,
         "extended": f.prefersExtendedRange, "hdr": f.supportsHighDynamicRange, "bounds": f.bounds]
    }
    for scale in [CGFloat(0), 1, 2, 3] {
        for gamut in [UIDisplayGamut.unspecified, .SRGB, .P3] {
            let traits = UITraitCollection(traitsFrom: [UITraitCollection(displayScale: scale), UITraitCollection(displayGamut: gamut)])
            r.record(String(Double(scale)) + "_" + String(gamut.rawValue), values(UIGraphicsImageRendererFormat(for: traits)))
        }
    }
}
