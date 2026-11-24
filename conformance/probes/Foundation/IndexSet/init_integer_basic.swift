// SPDX-License-Identifier: Apache-2.0
// A set made from one integer holds exactly it.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_integer_basic(_ r: Recorder) {
    let s = IndexSet(integer: 5)
    r.record("members", Array(s))
    r.record("count", s.count)
}
