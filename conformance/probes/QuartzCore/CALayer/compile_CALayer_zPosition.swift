// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_zPosition(_ r: Recorder) {
    let _: (CALayer) -> CGFloat = { $0.zPosition }
    let _: (CALayer, CGFloat) -> Void = { $0.zPosition = $1 }
    r.record("compiled", true)
}
