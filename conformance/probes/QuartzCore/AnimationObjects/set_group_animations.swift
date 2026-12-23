// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_set_group_animations(_ r: Recorder) {
    let first = CABasicAnimation(keyPath: "opacity")
    let second = CAKeyframeAnimation(keyPath: "position")
    first.isRemovedOnCompletion = false
    let group = CAAnimationGroup()
    group.duration = 2
    group.animations = [first, second]
    r.record("count", group.animations?.count ?? -1)
    r.record("same", [group.animations?.first === first, group.animations?.last === second])
    r.record("childDurations", [first.duration, second.duration])
    r.record("childRemoved", first.isRemovedOnCompletion)
    first.duration = 5
    r.record("seenThroughGroup", group.animations?.first?.duration ?? -1)
    group.animations = []
    r.record("emptied", group.animations?.count ?? -1)
}
