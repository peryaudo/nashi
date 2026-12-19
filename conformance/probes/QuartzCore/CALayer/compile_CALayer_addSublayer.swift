// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_addSublayer(_ r: Recorder) {
    let _: (CALayer, CALayer) -> Void = { $0.addSublayer($1) }
    r.record("compiled", true)
}
