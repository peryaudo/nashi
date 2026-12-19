// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_conformances_CGPatternCallbacks(_ r: Recorder) {
    func check<T: BitwiseCopyable & Sendable>(_: T.Type) {}
    check(CGPatternCallbacks.self)
    r.record("compiles", true)
}
