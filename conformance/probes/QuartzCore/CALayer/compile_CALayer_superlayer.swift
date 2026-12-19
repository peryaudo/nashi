// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_superlayer(_ r: Recorder) {
    let _: (CALayer) -> CALayer? = { $0.superlayer }
    r.record("compiled", true)
}
