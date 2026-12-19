// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_zPosition_signed_limits(_ r: Recorder) {
    let layer = CALayer()
    let limit = CGFloat(Float.greatestFiniteMagnitude)
    let inputs: [CGFloat] = [-CGFloat.infinity, -1e39, -limit, limit, 1e39, CGFloat.infinity]
    for (index, value) in inputs.enumerated() {
        layer.zPosition = value
        r.record("stored-" + String(index), Double(layer.zPosition))
    }
}
