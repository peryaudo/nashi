// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_contentsRect(_ r: Recorder) {
    let _: (CALayer) -> CGRect = { $0.contentsRect }
    let _: (CALayer, CGRect) -> Void = { $0.contentsRect = $1 }
    r.record("compiled", true)
}
