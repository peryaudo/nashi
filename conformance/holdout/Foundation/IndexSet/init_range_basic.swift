// SPDX-License-Identifier: Apache-2.0
// A set made from a half-open range holds every integer of it.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_range_basic(_ r: Recorder) {
    let s = IndexSet(integersIn: 2..<6)
    r.record("members", Array(s))
}
