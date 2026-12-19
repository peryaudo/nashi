// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_bounds_default(_ r: Recorder) {
    let layer = CALayer()
    r.record("default", [Double(layer.bounds.origin.x), Double(layer.bounds.origin.y), Double(layer.bounds.size.width), Double(layer.bounds.size.height)])
}
