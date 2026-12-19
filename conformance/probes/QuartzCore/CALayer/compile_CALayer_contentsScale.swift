// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_contentsScale(_ r: Recorder) {
    let _: (CALayer) -> CGFloat = { $0.contentsScale }
    let _: (CALayer, CGFloat) -> Void = { $0.contentsScale = $1 }
    r.record("compiled", true)
}
