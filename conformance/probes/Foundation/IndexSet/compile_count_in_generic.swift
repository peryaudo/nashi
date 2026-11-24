// SPDX-License-Identifier: Apache-2.0
// Compile probe: count(in:) taking any RangeExpression of Int.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_count_in_generic(_ r: Recorder) {
    func call<R: RangeExpression>(_ s: IndexSet, _ x: R) -> Int where R.Bound == Int { s.count(in: x) }
    _ = call(IndexSet(), 1...2)
    r.record("compiles", true)
}
