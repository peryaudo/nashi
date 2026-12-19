// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_contains(_ r: Recorder) {
    let _: (CALayer, CGPoint) -> Bool = { $0.contains($1) }
    r.record("compiled", true)
}
