// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit
import CoreFoundation

func probe_CoreGraphics_BlendModes_compile_CGContext_beginTransparencyLayer_auxiliaryInfo(_ r: Recorder) {
    let value: (CGContext, CFDictionary?) -> Void = { context, info in context.beginTransparencyLayer(auxiliaryInfo: info) }
    _ = value
    r.record("compiles", true)
}
