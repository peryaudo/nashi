// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: a range without a lower bound starts at zero.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_generic_partial_up_to(_ r: Recorder) {
    let s = IndexSet(integersIn: ..<4)
    r.record("members", Array(s))
}
