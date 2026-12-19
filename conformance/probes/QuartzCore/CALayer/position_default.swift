// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_position_default(_ r: Recorder) {
    let layer = CALayer()
    r.record("default", [Double(layer.position.x), Double(layer.position.y)])
}
