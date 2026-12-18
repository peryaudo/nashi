// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_EdgeCoverage_compile_CGContext_setShouldAntialias(_ r: Recorder) {
    let f: (CGContext) -> (Bool) -> Void = CGContext.setShouldAntialias
    _ = f
    r.record("compiles", true)
}
