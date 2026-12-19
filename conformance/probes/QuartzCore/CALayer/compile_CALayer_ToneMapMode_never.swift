// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_ToneMapMode_never(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let _: () -> CALayer.ToneMapMode = { CALayer.ToneMapMode.never }
    }
    r.record("compiled", true)
}
