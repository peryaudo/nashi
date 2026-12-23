// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Watcher: NSObject, CAAnimationDelegate {}

@MainActor
func probe_QuartzCore_AnimationObjects_larch_puffin_who_keeps_whom(_ r: Recorder) {
    weak var held: Watcher?
    var group: CAAnimationGroup?
    autoreleasepool {
        let watcher = Watcher()
        held = watcher
        let child = CABasicAnimation()
        child.delegate = watcher
        group = CAAnimationGroup()
        group?.animations = [child]
    }
    r.record("heldThroughChild", held != nil)
    autoreleasepool { group = nil }
    r.record("afterGroupFreed", held != nil)
}
