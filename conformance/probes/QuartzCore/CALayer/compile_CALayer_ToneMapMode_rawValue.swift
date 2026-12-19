// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_ToneMapMode_rawValue(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let _: (CALayer.ToneMapMode) -> String = { $0.rawValue }
    }
    r.record("compiled", true)
}
