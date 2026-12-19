// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit
import CoreFoundation

func probe_CoreGraphics_BlendModes_compile_CGContext_beginTransparencyLayer_in_auxiliaryInfo(_ r: Recorder) {
    let value: (CGContext, CGRect, CFDictionary?) -> Void = { context, rect, info in context.beginTransparencyLayer(in: rect, auxiliaryInfo: info) }
    _ = value
    r.record("compiles", true)
}
