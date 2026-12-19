// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_insertSublayer_below(_ r: Recorder) {
    let _: (CALayer, CALayer, CALayer?) -> Void = { $0.insertSublayer($1, below: $2) }
    r.record("compiled", true)
}
