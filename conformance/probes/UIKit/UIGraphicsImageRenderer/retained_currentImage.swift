// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_retained_currentImage(_ r: Recorder) {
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
    r.record("image", sizeValues(kept!.currentImage.size))
}
