// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_opacity(_ r: Recorder) {
    let _: (CALayer) -> Float = { $0.opacity }
    let _: (CALayer, Float) -> Void = { $0.opacity = $1 }
    r.record("compiled", true)
}
