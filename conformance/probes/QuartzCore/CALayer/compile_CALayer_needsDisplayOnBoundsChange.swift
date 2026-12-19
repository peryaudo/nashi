// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_needsDisplayOnBoundsChange(_ r: Recorder) {
    let _: (CALayer) -> Bool = { $0.needsDisplayOnBoundsChange }
    let _: (CALayer, Bool) -> Void = { $0.needsDisplayOnBoundsChange = $1 }
    r.record("compiled", true)
}
