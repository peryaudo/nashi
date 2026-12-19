// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_sublayers_lifetime_flushed(_ r: Recorder) {
    let parent = CALayer()
    weak var child: CALayer?
    weak var control: CALayer?
    autoreleasepool {
        let local = CALayer()
        let standalone = CALayer()
        child = local
        control = standalone
        parent.addSublayer(local)
        withExtendedLifetime(standalone) {}
    }
    autoreleasepool {
        r.record("attachedBeforeFlush", child != nil)
        r.record("controlBeforeFlush", control != nil)
    }
    autoreleasepool { CATransaction.flush() }
    autoreleasepool {
        r.record("attachedAfterFlush", child != nil)
        r.record("linkedAfterFlush", child != nil && parent.sublayers?.first === child)
        r.record("controlAfterFlush", control != nil)
    }
    autoreleasepool { child?.removeFromSuperlayer() }
    autoreleasepool { r.record("removedBeforeFlush", child == nil) }
    autoreleasepool { CATransaction.flush() }
    autoreleasepool {
        r.record("removedAfterFlush", child == nil)
        r.record("parentEmpty", parent.sublayers?.isEmpty ?? true)
    }
    withExtendedLifetime(parent) {}
}
