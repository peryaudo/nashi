// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_setNeedsLayout(_ r: Recorder) {
    let _: (CALayer) -> Void = { $0.setNeedsLayout() }
    r.record("compiled", true)
}
