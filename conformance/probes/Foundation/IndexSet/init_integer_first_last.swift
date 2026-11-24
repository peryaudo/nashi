// SPDX-License-Identifier: Apache-2.0
// For a set of one integer, first and last are that integer.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_integer_first_last(_ r: Recorder) {
    let s = IndexSet(integer: 42)
    r.record("first", s.first)
    r.record("last", s.last)
    r.record("isEmpty", s.isEmpty)
}
