// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_minificationFilterBias(_ r: Recorder) {
    let _: (CALayer) -> Float = { $0.minificationFilterBias }
    let _: (CALayer, Float) -> Void = { $0.minificationFilterBias = $1 }
    r.record("compiled", true)
}
