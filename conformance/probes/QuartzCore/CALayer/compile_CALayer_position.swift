// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_position(_ r: Recorder) {
    let _: (CALayer) -> CGPoint = { $0.position }
    let _: (CALayer, CGPoint) -> Void = { $0.position = $1 }
    r.record("compiled", true)
}
