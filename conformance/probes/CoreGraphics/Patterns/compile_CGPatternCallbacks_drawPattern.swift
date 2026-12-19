// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGPatternCallbacks_drawPattern(_ r: Recorder) {
    var value = CGPatternCallbacks()
    value.drawPattern = { _, _ in }
    let _: CGPatternDrawPatternCallback? = value.drawPattern
    r.record("compiles", true)
}
