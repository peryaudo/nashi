// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_borderWidth(_ r: Recorder) {
    let _: (CALayer) -> CGFloat = { $0.borderWidth }
    let _: (CALayer, CGFloat) -> Void = { $0.borderWidth = $1 }
    r.record("compiled", true)
}
