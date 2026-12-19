// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_beginTransparencyLayer_in_auxiliaryInfo(_ r: Recorder) {
    let _: (CGContext) -> (CGRect, CFDictionary?) -> Void = CGContext.beginTransparencyLayer(in:auxiliaryInfo:)
    r.record("compiles", true)
}
