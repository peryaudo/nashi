// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Watcher: NSObject, CAAnimationDelegate {}

@MainActor
func probe_QuartzCore_AnimationObjects_copy_shared_objects(_ r: Recorder) {
    let k = CAKeyframeAnimation(keyPath: "position")
    k.timingFunction = CAMediaTimingFunction(name: .easeIn)
    k.valueFunction = CAValueFunction(name: .rotateZ)
    k.values = [NSObject()]
    let watcher = Watcher()
    k.delegate = watcher
    let c = k.copy() as! CAKeyframeAnimation
    r.record("delegate", c.delegate === watcher)
    r.record("timingFunction", c.timingFunction === k.timingFunction)
    r.record("valueFunction", c.valueFunction === k.valueFunction)
    r.record("value", (c.values?.first as AnyObject?) === (k.values?.first as AnyObject?))
    let child = CABasicAnimation()
    let group = CAAnimationGroup()
    group.animations = [child]
    let groupCopy = group.copy() as! CAAnimationGroup
    r.record("childCount", groupCopy.animations?.count ?? -1)
    r.record("child", groupCopy.animations?.first === child)
    let spring = CASpringAnimation(keyPath: "position")
    spring.stiffness = 210
    spring.autoreverses = true
    let springCopy = spring.copy() as! CASpringAnimation
    r.record("springCopy", [springCopy.stiffness, springCopy.autoreverses ? 1 : 0])
    r.record("springEqual", springCopy.isEqual(spring))
    let transition = CATransition()
    transition.type = .moveIn
    transition.subtype = .fromRight
    let transitionCopy = transition.copy() as! CATransition
    r.record("transitionCopy", [transitionCopy.type.rawValue, transitionCopy.subtype?.rawValue ?? "nil"])
}
