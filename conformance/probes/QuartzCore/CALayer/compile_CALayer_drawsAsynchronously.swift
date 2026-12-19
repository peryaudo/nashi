// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_drawsAsynchronously(_ r: Recorder) {
    let _: (CALayer) -> Bool = { $0.drawsAsynchronously }
    let _: (CALayer, Bool) -> Void = { $0.drawsAsynchronously = $1 }
    r.record("compiled", true)
}
