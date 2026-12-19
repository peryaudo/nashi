// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_maskedCorners(_ r: Recorder) {
    if #available(iOS 11.0, *) {
        let _: (CALayer) -> CACornerMask = { $0.maskedCorners }
        let _: (CALayer, CACornerMask) -> Void = { $0.maskedCorners = $1 }
    }
    r.record("compiled", true)
}
