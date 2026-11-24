// SPDX-License-Identifier: Apache-2.0
// insert(integersIn:) with ranges without a lower bound adds from zero.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_generic_partial_through(_ r: Recorder) {
    var s: IndexSet = [9]
    s.insert(integersIn: ...2)
    r.record("through", Array(s))
    s.insert(integersIn: ..<5)
    r.record("upTo", Array(s))
}
