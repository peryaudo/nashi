// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_anchorPoint(_ r: Recorder) {
    let _: (CALayer) -> CGPoint = { $0.anchorPoint }
    let _: (CALayer, CGPoint) -> Void = { $0.anchorPoint = $1 }
    r.record("compiled", true)
}
