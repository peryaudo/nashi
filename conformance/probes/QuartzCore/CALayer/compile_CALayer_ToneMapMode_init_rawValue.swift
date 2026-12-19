// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_ToneMapMode_init_rawValue(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let _: (String) -> CALayer.ToneMapMode = { CALayer.ToneMapMode(rawValue: $0) }
    }
    r.record("compiled", true)
}
