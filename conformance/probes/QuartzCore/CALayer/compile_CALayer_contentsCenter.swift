// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_contentsCenter(_ r: Recorder) {
    let _: (CALayer) -> CGRect = { $0.contentsCenter }
    let _: (CALayer, CGRect) -> Void = { $0.contentsCenter = $1 }
    r.record("compiled", true)
}
