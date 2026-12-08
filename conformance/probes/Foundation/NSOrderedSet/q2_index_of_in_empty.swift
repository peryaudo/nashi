// SPDX-License-Identifier: Apache-2.0
// Q2: index(of:) in the empty set.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_q2_index_of_in_empty(_ r: Recorder) {
    let i = NSOrderedSet().index(of: "a")
    r.record("index", i)
    r.record("not_found", i == NSNotFound)
}
