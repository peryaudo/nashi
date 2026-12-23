// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private final class Watcher: NSObject, CAAnimationDelegate {
    func animationDidStart(_ anim: CAAnimation) {}
    func animationDidStop(_ anim: CAAnimation, finished flag: Bool) {}
}

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CAAnimationDelegate(_ r: Recorder) {
    let delegate: any CAAnimationDelegate = Watcher()
    let _: any NSObjectProtocol = delegate
    let _: (CAAnimation) -> Void = { Watcher().animationDidStart($0) }
    let _: (CAAnimation, Bool) -> Void = { Watcher().animationDidStop($0, finished: $1) }
    r.record("compiled", true)
}
