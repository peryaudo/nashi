// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:Comparable, extension CGFloat : Comparable.
import Foundation
import ProbeKit

private func requiresComparable<T: Comparable>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_Comparable(_ r: Recorder) {
    r.record("compiles", requiresComparable(CGFloat.self))
}
