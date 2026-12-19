// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_shadowOffset(_ r: Recorder) {
    let _: (CALayer) -> CGSize = { $0.shadowOffset }
    let _: (CALayer, CGSize) -> Void = { $0.shadowOffset = $1 }
    r.record("compiled", true)
}
