// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_cornerCurveExpansionFactor(_ r: Recorder) {
    if #available(iOS 13.0, *) {
        let _: (CALayerCornerCurve) -> CGFloat = { CALayer.cornerCurveExpansionFactor($0) }
    }
    r.record("compiled", true)
}
