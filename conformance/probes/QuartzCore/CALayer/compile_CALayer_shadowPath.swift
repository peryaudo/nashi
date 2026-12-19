// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_shadowPath(_ r: Recorder) {
    let _: (CALayer) -> CGPath? = { $0.shadowPath }
    let _: (CALayer, CGPath?) -> Void = { $0.shadowPath = $1 }
    r.record("compiled", true)
}
