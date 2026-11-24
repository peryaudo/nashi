// SPDX-License-Identifier: Apache-2.0
// Compile probe: contains(integersIn:) taking any RangeExpression of Int.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_contains_integersIn_generic(_ r: Recorder) {
    func call<R: RangeExpression>(_ s: IndexSet, _ x: R) -> Bool where R.Bound == Int { s.contains(integersIn: x) }
    _ = call(IndexSet(), 1...2)
    r.record("compiles", true)
}
