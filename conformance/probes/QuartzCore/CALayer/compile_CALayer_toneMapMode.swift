// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_toneMapMode(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let _: (CALayer) -> CALayer.ToneMapMode = { $0.toneMapMode }
        let _: (CALayer, CALayer.ToneMapMode) -> Void = { $0.toneMapMode = $1 }
    }
    r.record("compiled", true)
}
