// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_addLines_between(_ r: Recorder) {
    let _: (CGContext) -> ([CGPoint]) -> Void = CGContext.addLines(between:)
    r.record("compiles", true)
}
