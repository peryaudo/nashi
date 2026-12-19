// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_setAffineTransform(_ r: Recorder) {
    let _: (CALayer, CGAffineTransform) -> Void = { $0.setAffineTransform($1) }
    r.record("compiled", true)
}
