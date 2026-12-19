// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_retained_cgContext(_ r: Recorder) {
    func sizeValues(_ size: CGSize) -> [Double] {
        [Double(size.width), Double(size.height)]
    }

    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    var kept: UIGraphicsImageRendererContext?
    let im = renderer.image { c in kept = c }
    kept!.cgContext.fill(CGRect(x: 3, y: 4, width: 12, height: 8))
    r.record("image", sizeValues(im.size))
}
