// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_addSublayer_cycle(_ r: Recorder) {
    let a = CALayer(), b = CALayer()
    a.addSublayer(b)
    b.addSublayer(a)
    r.record("cycle", a.superlayer === b)
    a.removeFromSuperlayer()
}
