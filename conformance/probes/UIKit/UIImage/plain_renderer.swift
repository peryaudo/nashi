// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_plain_renderer(_ r: Recorder) {
    func canvas(_ w: CGFloat, _ h: CGFloat, _ scale: CGFloat = 1, _ draw: (CGContext) -> Void) -> UIImage {
        let f = UIGraphicsImageRendererFormat()
        f.scale = scale
        f.opaque = false
        f.preferredRange = .standard
        return UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: f).image { draw($0.cgContext) }
    }
    func plain(_ image: UIImage) -> [String: Any] {
        ["animated": image.images != nil, "duration": image.duration, "symbol": image.isSymbolImage,
         "rtl": image.flipsForRightToLeftLayoutDirection,
         "baseline": image.baselineOffsetFromBottom.map { [Double($0)] } ?? [], "hdr": image.isHighDynamicRange]
    }
    r.record("plain", plain(canvas(24,24) { _ in }))
}
