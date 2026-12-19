// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_addRects(_ r: Recorder) {
    let _: (CGContext) -> ([CGRect]) -> Void = CGContext.addRects(_:)
    r.record("compiles", true)
}
