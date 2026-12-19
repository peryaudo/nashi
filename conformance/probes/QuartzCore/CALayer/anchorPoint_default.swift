// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_anchorPoint_default(_ r: Recorder) {
    let layer = CALayer()
    r.record("default", [Double(layer.anchorPoint.x), Double(layer.anchorPoint.y)])
}
