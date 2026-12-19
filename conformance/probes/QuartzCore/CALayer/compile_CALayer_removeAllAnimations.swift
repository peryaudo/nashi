// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_removeAllAnimations(_ r: Recorder) {
    let _: (CALayer) -> Void = { $0.removeAllAnimations() }
    r.record("compiled", true)
}
