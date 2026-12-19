// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_superlayer_lifetime_flushed(_ r: Recorder) {
    let child = CALayer()
    weak var parent: CALayer?
    weak var control: CALayer?
    autoreleasepool {
        let local = CALayer()
        let standalone = CALayer()
        parent = local
        control = standalone
        local.addSublayer(child)
        withExtendedLifetime(standalone) {}
    }
    autoreleasepool {
        r.record("parentBeforeFlush", parent != nil)
        r.record("linkedBeforeFlush", child.superlayer != nil)
        r.record("controlBeforeFlush", control != nil)
    }
    autoreleasepool { CATransaction.flush() }
    autoreleasepool {
        r.record("parentAfterFlush", parent != nil)
        r.record("linkedAfterFlush", child.superlayer != nil)
        r.record("controlAfterFlush", control != nil)
    }
    withExtendedLifetime(child) {}
}
