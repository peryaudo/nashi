// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGContext_setPatternPhase(_ r: Recorder) {
    let _: (CGContext) -> (CGSize) -> Void = CGContext.setPatternPhase
    r.record("compiles", true)
}
