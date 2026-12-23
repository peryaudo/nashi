// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit


@MainActor
func probe_QuartzCore_CALayer_new_layer_needsLayout_state(_ r: Recorder) {
    let layer = CALayer()
    r.record("new", layer.needsLayout())
    layer.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
    r.record("framed", layer.needsLayout())
    layer.setNeedsLayout()
    r.record("marked", layer.needsLayout())
}
