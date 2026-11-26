// SPDX-License-Identifier: Apache-2.0
// Equality of Just publishers serves the collection algorithms.
import Combine
import ProbeKit

func probe_Combine_Sink_just_equal_in_collection(_ r: Recorder) {
    let list = [Just(1), Just(2), Just(3)]
    r.record("contains", list.contains(Just(2)))
    r.record("index", list.firstIndex(of: Just(3)))
    r.record("missing", list.contains(Just(4)))
}
