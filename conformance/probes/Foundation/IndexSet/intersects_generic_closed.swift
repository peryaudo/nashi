// SPDX-License-Identifier: Apache-2.0
// intersects(integersIn:) with a closed range counts its upper bound.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_intersects_generic_closed(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("reachesMember", s.intersects(integersIn: 5...7))
    r.record("gapOnly", s.intersects(integersIn: 5...6))
}
