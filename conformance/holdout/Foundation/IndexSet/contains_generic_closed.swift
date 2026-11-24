// SPDX-License-Identifier: Apache-2.0
// contains(integersIn:) with a closed range tests its upper bound too.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_contains_generic_closed(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("inside", s.contains(integersIn: 1...4))
    r.record("oneTooFar", s.contains(integersIn: 1...5))
    r.record("single", s.contains(integersIn: 13...13))
}
