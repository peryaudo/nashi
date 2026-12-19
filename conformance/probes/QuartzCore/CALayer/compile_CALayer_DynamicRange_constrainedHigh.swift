// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_DynamicRange_constrainedHigh(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: () -> CALayer.DynamicRange = { CALayer.DynamicRange.constrainedHigh }
    }
    r.record("compiled", true)
}
