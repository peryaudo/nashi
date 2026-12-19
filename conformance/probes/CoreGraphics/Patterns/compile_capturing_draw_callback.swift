// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_capturing_draw_callback(_ r: Recorder) {
    var calls = 0
    let _: CGPatternDrawPatternCallback = { _, _ in
        calls += 1
    }
    r.record("compiles", true)
}
