// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_contentsFormat(_ r: Recorder) {
    let _: (CALayer) -> CALayerContentsFormat = { $0.contentsFormat }
    let _: (CALayer, CALayerContentsFormat) -> Void = { $0.contentsFormat = $1 }
    r.record("compiled", true)
}
