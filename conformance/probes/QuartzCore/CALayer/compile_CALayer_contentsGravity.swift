// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_contentsGravity(_ r: Recorder) {
    let _: (CALayer) -> CALayerContentsGravity = { $0.contentsGravity }
    let _: (CALayer, CALayerContentsGravity) -> Void = { $0.contentsGravity = $1 }
    r.record("compiled", true)
}
