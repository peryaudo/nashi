// SPDX-License-Identifier: Apache-2.0
// intersects(integersIn:) with a range without an upper bound.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_intersects_generic_partial_from(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("fromLast", s.intersects(integersIn: 13...))
    r.record("pastLast", s.intersects(integersIn: 14...))
}
