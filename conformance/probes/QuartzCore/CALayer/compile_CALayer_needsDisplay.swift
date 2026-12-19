// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_needsDisplay(_ r: Recorder) {
    let _: (CALayer) -> Bool = { $0.needsDisplay() }
    r.record("compiled", true)
}
