// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: a range through a value starts at zero and includes the value.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_generic_partial_through(_ r: Recorder) {
    let s = IndexSet(integersIn: ...4)
    r.record("members", Array(s))
}
