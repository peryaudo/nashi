// SPDX-License-Identifier: Apache-2.0
// The SetAlgebra initializer from a sequence of integers.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_from_sequence(_ r: Recorder) {
    let s = IndexSet([9, 2, 2, 5] as [Int])
    r.record("members", Array(s))
}
