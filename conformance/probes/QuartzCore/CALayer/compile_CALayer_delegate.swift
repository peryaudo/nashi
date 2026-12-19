// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_delegate(_ r: Recorder) {
    let _: (CALayer) -> (any CALayerDelegate)? = { $0.delegate }
    let _: (CALayer, (any CALayerDelegate)?) -> Void = { $0.delegate = $1 }
    r.record("compiled", true)
}
