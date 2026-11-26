// SPDX-License-Identifier: Apache-2.0
// Storing one AnyCancellable in an array twice appends it twice.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_store_array_twice(_ r: Recorder) {
    let cancellable = AnyCancellable {}
    var list: [AnyCancellable] = []
    cancellable.store(in: &list)
    cancellable.store(in: &list)
    r.record("count", list.count)
    r.record("all the instance", list.allSatisfy { $0 === cancellable })
}
