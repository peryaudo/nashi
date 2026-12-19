// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_position_infinity(_ r: Recorder) {
    let layer = CALayer()
    layer.position = CGPoint(x: .infinity, y: 20)
    r.record("stored", layer.position)
}
