// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_sublayers(_ r: Recorder) {
    let _: (CALayer) -> [CALayer]? = { $0.sublayers }
    let _: (CALayer, [CALayer]?) -> Void = { $0.sublayers = $1 }
    r.record("compiled", true)
}
