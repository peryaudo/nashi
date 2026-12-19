// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_plum_bluebird_feather(_ r: Recorder) {
    func components(_ rect: CGRect) -> [Double] {
        [Double(rect.origin.x), Double(rect.origin.y), Double(rect.size.width), Double(rect.size.height)]
    }
    let layer = CALayer()
    for (i, value) in [CGRect(x: 0.25, y: 0.375, width: 0.5, height: 0.75),
                       CGRect(x: -0.5, y: 0.5, width: 2, height: 1),
                       CGRect(x: 1, y: 0, width: -1, height: 1), .zero].enumerated() {
        layer.contentsCenter = value
        r.record("stored" + String(i), components(layer.contentsCenter))
    }
}
