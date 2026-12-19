// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_minificationFilter(_ r: Recorder) {
    let _: (CALayer) -> CALayerContentsFilter = { $0.minificationFilter }
    let _: (CALayer, CALayerContentsFilter) -> Void = { $0.minificationFilter = $1 }
    r.record("compiled", true)
}
