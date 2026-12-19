// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_backgroundColor_storage(_ r: Recorder) {
    let layer = CALayer()
    let colors = [CGColor(srgbRed: 0.2, green: 0.4, blue: 0.6, alpha: 1), CGColor(gray: 0.3, alpha: 1), CGColor(srgbRed: 0.7, green: 0.2, blue: 0.4, alpha: 0.5)]
    for (index, color) in colors.enumerated() {
        layer.backgroundColor = color
        let stored = layer.backgroundColor
        r.record("same-"+String(index), stored === color)
        r.record("space-"+String(index), stored?.colorSpace?.name as String?)
        r.record("components-"+String(index), stored?.components?.map { Double($0) })
    }
    layer.backgroundColor = nil
    r.record("nil", layer.backgroundColor == nil)
}
