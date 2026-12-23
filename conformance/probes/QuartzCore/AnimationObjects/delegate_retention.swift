// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Watcher: NSObject, CAAnimationDelegate {}

@MainActor
func probe_QuartzCore_AnimationObjects_delegate_retention(_ r: Recorder) {
    let animation = CABasicAnimation()
    weak var first: Watcher?
    weak var second: Watcher?
    autoreleasepool {
        let watcher = Watcher()
        first = watcher
        animation.delegate = watcher
    }
    r.record("heldByAnimation", first != nil)
    autoreleasepool {
        let watcher = Watcher()
        second = watcher
        animation.delegate = watcher
    }
    r.record("oldAfterReplacing", first != nil)
    r.record("newHeld", second != nil)
    autoreleasepool { animation.delegate = nil }
    r.record("afterClearing", second != nil)
}
