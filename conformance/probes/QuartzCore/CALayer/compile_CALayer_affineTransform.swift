// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_affineTransform(_ r: Recorder) {
    let _: (CALayer) -> CGAffineTransform = { $0.affineTransform() }
    r.record("compiled", true)
}
