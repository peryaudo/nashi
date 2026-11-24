// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexSet.Index is a type with the documented conformances.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_type_Index(_ r: Recorder) {
    func need<T: Comparable & CustomStringConvertible & Sendable>(_: T.Type) {}
    need(IndexSet.Index.self)
    r.record("compiles", true)
}
