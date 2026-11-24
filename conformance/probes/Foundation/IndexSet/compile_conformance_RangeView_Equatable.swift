// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexSet.RangeView is Equatable.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_conformance_RangeView_Equatable(_ r: Recorder) {
    func need<T: Equatable>(_: T.Type) {}
    need(IndexSet.RangeView.self)
    r.record("compiles", true)
}
