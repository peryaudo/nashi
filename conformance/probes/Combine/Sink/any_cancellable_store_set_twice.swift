// SPDX-License-Identifier: Apache-2.0
// Storing one AnyCancellable in a set twice leaves one entry.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_store_set_twice(_ r: Recorder) {
    let cancellable = AnyCancellable {}
    var set = Set<AnyCancellable>()
    for _ in 0..<2 {
        cancellable.store(in: &set)
    }
    r.record("count", set.count)
}
