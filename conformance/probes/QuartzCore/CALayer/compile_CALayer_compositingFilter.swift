// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_compositingFilter(_ r: Recorder) {
    let _: (CALayer) -> Any? = { $0.compositingFilter }
    let _: (CALayer, Any?) -> Void = { $0.compositingFilter = $1 }
    r.record("compiled", true)
}
