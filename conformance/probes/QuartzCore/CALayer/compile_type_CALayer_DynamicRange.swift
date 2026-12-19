// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_type_CALayer_DynamicRange(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: CALayer.DynamicRange.Type = CALayer.DynamicRange.self
    }
    r.record("compiled", true)
}
