// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_set_negative(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 80, height: 40)
    layer.position = CGPoint(x: 120, y: 90)
    layer.frame = CGRect(x: 100, y: 100, width: -40, height: -60)
    r.record("bounds", layer.bounds)
    r.record("position", layer.position)
    r.record("frame", layer.frame)
}
