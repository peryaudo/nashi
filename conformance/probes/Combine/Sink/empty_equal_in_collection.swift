// SPDX-License-Identifier: Apache-2.0
// Equality of Empty publishers serves the collection algorithms.
import Combine
import ProbeKit

func probe_Combine_Sink_empty_equal_in_collection(_ r: Recorder) {
    let list = [Empty<Int, Never>(), Empty<Int, Never>()]
    r.record("contains finishing", list.contains(Empty<Int, Never>(completeImmediately: true)))
    r.record("contains waiting", list.contains(Empty<Int, Never>(completeImmediately: false)))
}
