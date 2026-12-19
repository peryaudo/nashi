// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_empty_negative_10_10_image(_ r: Recorder) {
    func sizeValues(_ size: CGSize) -> [Double] {
        [Double(size.width), Double(size.height)]
    }

    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: -10, height: 10), format: f)
    var count = 0
    let result = renderer.image { _ in count += 1 }
    r.record("calls", count)
    r.record("size", sizeValues(result.size))
    r.record("hasCGImage", result.cgImage != nil)
}
