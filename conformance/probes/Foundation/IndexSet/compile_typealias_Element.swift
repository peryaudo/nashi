// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexSet.Element is Int.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_typealias_Element(_ r: Recorder) {
    func same<T>(_: T.Type, _: T.Type) {}
    same(IndexSet.Element.self, Int.self)
    r.record("compiles", true)
}
