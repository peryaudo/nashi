// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_preferredDynamicRange(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: (CALayer) -> CALayer.DynamicRange = { $0.preferredDynamicRange }
        let _: (CALayer, CALayer.DynamicRange) -> Void = { $0.preferredDynamicRange = $1 }
    }
    r.record("compiled", true)
}
