// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_removeFromSuperlayer(_ r: Recorder) {
    let _: (CALayer) -> Void = { $0.removeFromSuperlayer() }
    r.record("compiled", true)
}
