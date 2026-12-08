// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:Numeric, extension CGFloat : Numeric.
import Foundation
import ProbeKit

private func requiresNumeric<T: Numeric>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_Numeric(_ r: Recorder) {
    r.record("compiles", requiresNumeric(CGFloat.self))
}
