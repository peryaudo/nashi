// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_type_CALayer_ToneMapMode(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let _: CALayer.ToneMapMode.Type = CALayer.ToneMapMode.self
    }
    r.record("compiled", true)
}
