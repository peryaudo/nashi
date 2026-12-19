// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_sublayers_lifetime(_ r: Recorder) {
    let parent = CALayer()
    weak var child: CALayer?
    autoreleasepool {
        let local = CALayer()
        child = local
        parent.addSublayer(local)
    }
    r.record("alive", child != nil)
    autoreleasepool { child?.removeFromSuperlayer() }
    r.record("removed", child == nil)
}
