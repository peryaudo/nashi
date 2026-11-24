// SPDX-License-Identifier: Apache-2.0
// Compile probe: insert(integersIn:) taking any RangeExpression of Int.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_insert_integersIn_generic(_ r: Recorder) {
    func call<R: RangeExpression>(_ s: inout IndexSet, _ x: R) where R.Bound == Int { s.insert(integersIn: x) }
    var s = IndexSet()
    call(&s, 1...2)
    r.record("compiles", true)
}
