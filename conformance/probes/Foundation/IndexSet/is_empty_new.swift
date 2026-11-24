// SPDX-License-Identifier: Apache-2.0
// isEmpty is true for new and for empty-range sets.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_is_empty_new(_ r: Recorder) {
    r.record("new", IndexSet().isEmpty)
    r.record("emptyRange", IndexSet(integersIn: 7..<7).isEmpty)
}
