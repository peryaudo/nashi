// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_superlayer_lifetime(_ r: Recorder) {
    let child = CALayer()
    weak var parent: CALayer?
    autoreleasepool {
        let local = CALayer()
        parent = local
        local.addSublayer(child)
    }
    r.record("released", parent == nil)
    r.record("detached", child.superlayer == nil)
}
