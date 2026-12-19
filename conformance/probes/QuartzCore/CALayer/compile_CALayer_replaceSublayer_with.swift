// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_replaceSublayer_with(_ r: Recorder) {
    let _: (CALayer, CALayer, CALayer) -> Void = { $0.replaceSublayer($1, with: $2) }
    r.record("compiled", true)
}
