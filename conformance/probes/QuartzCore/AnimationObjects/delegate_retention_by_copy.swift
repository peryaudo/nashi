// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Watcher: NSObject, CAAnimationDelegate {}

@MainActor
func probe_QuartzCore_AnimationObjects_delegate_retention_by_copy(_ r: Recorder) {
    weak var held: Watcher?
    var copy: CABasicAnimation?
    autoreleasepool {
        let watcher = Watcher()
        held = watcher
        let original = CABasicAnimation()
        original.delegate = watcher
        copy = original.copy() as? CABasicAnimation
    }
    r.record("afterOriginalFreed", held != nil)
    r.record("copyHasDelegate", copy?.delegate != nil)
    autoreleasepool { copy = nil }
    r.record("afterCopyFreed", held != nil)
}
