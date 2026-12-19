// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_conformances_CGPattern(_ r: Recorder) {
    func check<T: Equatable & Hashable>(_: T.Type) {}
    check(CGPattern.self)
    r.record("compiles", true)
}
