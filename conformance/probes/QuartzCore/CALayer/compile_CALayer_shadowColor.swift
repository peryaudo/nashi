// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_shadowColor(_ r: Recorder) {
    let _: (CALayer) -> CGColor? = { $0.shadowColor }
    let _: (CALayer, CGColor?) -> Void = { $0.shadowColor = $1 }
    r.record("compiled", true)
}
