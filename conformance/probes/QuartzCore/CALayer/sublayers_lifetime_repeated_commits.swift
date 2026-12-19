// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_sublayers_lifetime_repeated_commits(_ r: Recorder) {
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
    autoreleasepool { CATransaction.flush() }
    autoreleasepool { r.record("attached", child != nil) }
    autoreleasepool { child?.removeFromSuperlayer() }
    autoreleasepool { r.record("removedBeforeFlush", child == nil) }
    autoreleasepool { CATransaction.flush() }
    autoreleasepool { r.record("removedAfterFlush", child == nil) }
    for index in 1...3 {
        autoreleasepool {
            CATransaction.begin()
            parent.position = CGPoint(x: index * 10, y: index * 20)
            CATransaction.commit()
            CATransaction.flush()
        }
        autoreleasepool {
            r.record("releasedAfterCommit-" + String(index), child == nil)
            r.record("controlReleased-" + String(index), control == nil)
            r.record("parentEmpty-" + String(index), parent.sublayers?.isEmpty ?? true)
        }
    }
    withExtendedLifetime(parent) {}
}
