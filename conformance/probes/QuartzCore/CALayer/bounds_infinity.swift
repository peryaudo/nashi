// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_bounds_infinity(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 5, y: 6, width: CGFloat.infinity, height: 40)
    r.record("stored", [Double(layer.bounds.origin.x), Double(layer.bounds.origin.y), Double(layer.bounds.size.width), Double(layer.bounds.size.height)])
}
