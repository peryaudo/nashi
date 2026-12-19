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
    let im = renderer.image { _ in }
    r.record("size", sizeValues(im.size))
}
