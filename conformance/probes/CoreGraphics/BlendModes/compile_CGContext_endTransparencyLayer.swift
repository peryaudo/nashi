// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_compile_CGContext_endTransparencyLayer(_ r: Recorder) {
    let value: (CGContext) -> Void = { context in context.endTransparencyLayer() }
    _ = value
    r.record("compiles", true)
}
