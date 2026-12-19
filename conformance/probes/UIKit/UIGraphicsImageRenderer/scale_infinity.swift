// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_scale_infinity(_ r: Recorder) {
    func sizeValues(_ size: CGSize) -> [Double] {
        [Double(size.width), Double(size.height)]
    }

    let f = UIGraphicsImageRendererFormat()
    f.scale = CGFloat.infinity
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)
    r.record("scale", String(describing: f.scale))
    var calls = 0
    let im = renderer.image { _ in calls += 1 }
    r.record("calls", calls)
    r.record("imageScale", Double(im.scale))
    r.record("hasCGImage", im.cgImage != nil)
    r.record("size", sizeValues(im.size))
}
