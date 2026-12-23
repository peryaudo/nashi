// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransaction_compile_CATransaction_values(_ r: Recorder) {
    let _: () -> CFTimeInterval = { CATransaction.animationDuration() }
    let _: (Double) -> Void = { CATransaction.setAnimationDuration($0) }
    let _: (CFTimeInterval) -> Double = { $0 }
    let _: () -> CAMediaTimingFunction? = { CATransaction.animationTimingFunction() }
    let _: (CAMediaTimingFunction?) -> Void = { CATransaction.setAnimationTimingFunction($0) }
    let _: () -> Bool = { CATransaction.disableActions() }
    let _: (Bool) -> Void = { CATransaction.setDisableActions($0) }
    let _: () -> (() -> Void)? = { CATransaction.completionBlock() }
    let _: ((() -> Void)?) -> Void = { CATransaction.setCompletionBlock($0) }
    r.record("compiled", true)
}
