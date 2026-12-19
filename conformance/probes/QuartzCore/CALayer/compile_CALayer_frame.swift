// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_frame(_ r: Recorder) {
    let _: (CALayer) -> CGRect = { $0.frame }
    let _: (CALayer, CGRect) -> Void = { $0.frame = $1 }
    r.record("compiled", true)
}
