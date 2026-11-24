// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexSet.RangeView is a bidirectional collection of Range<Int>.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_type_RangeView(_ r: Recorder) {
    func need<T: BidirectionalCollection & Sendable>(_: T.Type) where T.Element == Range<IndexSet.Element> {}
    need(IndexSet.RangeView.self)
    r.record("compiles", true)
}
