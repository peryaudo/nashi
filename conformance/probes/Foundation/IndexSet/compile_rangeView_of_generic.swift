// SPDX-License-Identifier: Apache-2.0
// Compile probe: rangeView(of:) taking any RangeExpression of Int.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_rangeView_of_generic(_ r: Recorder) {
    func call<R: RangeExpression>(_ s: IndexSet, _ x: R) -> IndexSet.RangeView where R.Bound == Int { s.rangeView(of: x) }
    _ = call(IndexSet(), 1...2)
    r.record("compiles", true)
}
