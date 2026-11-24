// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(integersIn:) taking any RangeExpression of Int.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_init_integersIn_generic(_ r: Recorder) {
    func make<R: RangeExpression>(_ x: R) -> IndexSet where R.Bound == Int { IndexSet(integersIn: x) }
    _ = make(1...2)
    r.record("compiles", true)
}
