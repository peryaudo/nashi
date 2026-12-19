// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_edgeAntialiasingMask(_ r: Recorder) {
    let _: (CALayer) -> CAEdgeAntialiasingMask = { $0.edgeAntialiasingMask }
    let _: (CALayer, CAEdgeAntialiasingMask) -> Void = { $0.edgeAntialiasingMask = $1 }
    r.record("compiled", true)
}
