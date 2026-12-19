// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_DynamicRange_init_rawValue(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: (String) -> CALayer.DynamicRange = { CALayer.DynamicRange(rawValue: $0) }
    }
    r.record("compiled", true)
}
