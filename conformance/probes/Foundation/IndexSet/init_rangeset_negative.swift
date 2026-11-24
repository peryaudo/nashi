// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: when the RangeSet initializer fails; tried with negative integers.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_rangeset_negative(_ r: Recorder) {
    let s = IndexSet(integersIn: RangeSet(-3..<2))
    r.record("isNil", s == nil)
}
