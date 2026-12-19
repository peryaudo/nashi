// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_hitTest(_ r: Recorder) {
    let _: (CALayer, CGPoint) -> CALayer? = { $0.hitTest($1) }
    r.record("compiled", true)
}
