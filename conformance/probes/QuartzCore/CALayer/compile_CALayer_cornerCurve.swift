// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_cornerCurve(_ r: Recorder) {
    if #available(iOS 13.0, *) {
        let _: (CALayer) -> CALayerCornerCurve = { $0.cornerCurve }
        let _: (CALayer, CALayerCornerCurve) -> Void = { $0.cornerCurve = $1 }
    }
    r.record("compiled", true)
}
