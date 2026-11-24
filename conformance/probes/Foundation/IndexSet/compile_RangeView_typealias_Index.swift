// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexSet.RangeView.Index is Int.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_RangeView_typealias_Index(_ r: Recorder) {
    func same<T>(_: T.Type, _: T.Type) {}
    same(IndexSet.RangeView.Index.self, Int.self)
    r.record("compiles", true)
}
