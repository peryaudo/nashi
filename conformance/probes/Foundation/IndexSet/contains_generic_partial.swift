// SPDX-License-Identifier: Apache-2.0
// contains(integersIn:) with ranges without a lower bound tests from zero.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_contains_generic_partial(_ r: Recorder) {
    let s = IndexSet(integersIn: 0..<6)
    r.record("through5", s.contains(integersIn: ...5))
    r.record("upTo6", s.contains(integersIn: ..<6))
    r.record("through6", s.contains(integersIn: ...6))
}
