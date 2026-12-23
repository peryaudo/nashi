// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_juniper_marten_nested_copies(_ r: Recorder) {
    let inner = CAAnimationGroup()
    let leaf = CATransition()
    inner.animations = [leaf]
    let outer = CAAnimationGroup()
    outer.animations = [inner]
    let c = outer.copy() as! CAAnimationGroup
    let copiedInner = c.animations?.first as? CAAnimationGroup
    r.record("inner", copiedInner === inner)
    r.record("leaf", copiedInner?.animations?.first === leaf)
    leaf.duration = 7
    r.record("seen", copiedInner?.animations?.first?.duration ?? -1)
}
