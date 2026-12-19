// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_allowsEdgeAntialiasing(_ r: Recorder) {
    let _: (CALayer) -> Bool = { $0.allowsEdgeAntialiasing }
    let _: (CALayer, Bool) -> Void = { $0.allowsEdgeAntialiasing = $1 }
    r.record("compiled", true)
}
