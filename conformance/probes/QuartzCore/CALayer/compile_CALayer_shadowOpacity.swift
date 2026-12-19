// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_shadowOpacity(_ r: Recorder) {
    let _: (CALayer) -> Float = { $0.shadowOpacity }
    let _: (CALayer, Float) -> Void = { $0.shadowOpacity = $1 }
    r.record("compiled", true)
}
