// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_addSublayer_self(_ r: Recorder) {
    let layer = CALayer()
    layer.addSublayer(layer)
    r.record("selfParent", layer.superlayer === layer)
    layer.removeFromSuperlayer()
}
