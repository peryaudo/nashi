// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_conformances_CGPatternTiling(_ r: Recorder) {
    func check<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable>(_: T.Type) {}
    check(CGPatternTiling.self)
    r.record("compiles", true)
}
