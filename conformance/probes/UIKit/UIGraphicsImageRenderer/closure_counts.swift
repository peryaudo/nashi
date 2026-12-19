// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_closure_counts(_ r: Recorder) {
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    for range in [UIGraphicsImageRendererFormat.Range.standard, .automatic] {
        f.preferredRange = range
        let rr = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 30), format: f)
        var count = 0
        _ = rr.image { _ in count += 1 }
        let imageCount = count
        count = 0
        _ = rr.pngData { _ in count += 1 }
        let pngCount = count
        count = 0
        _ = rr.jpegData(withCompressionQuality: 0.5) { _ in count += 1 }
        r.record(String(range.rawValue), [imageCount, pngCount, count])
    }
}
