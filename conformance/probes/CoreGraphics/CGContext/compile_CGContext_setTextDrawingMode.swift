// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_setTextDrawingMode(_ r: Recorder) {
    let _: (CGContext) -> (CGTextDrawingMode) -> Void = CGContext.setTextDrawingMode(_:)
    r.record("compiles", true)
}
