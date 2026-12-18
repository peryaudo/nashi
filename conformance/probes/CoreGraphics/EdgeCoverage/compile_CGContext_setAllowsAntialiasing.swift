// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_EdgeCoverage_compile_CGContext_setAllowsAntialiasing(_ r: Recorder) {
    let f: (CGContext) -> (Bool) -> Void = CGContext.setAllowsAntialiasing
    _ = f
    r.record("compiles", true)
}
