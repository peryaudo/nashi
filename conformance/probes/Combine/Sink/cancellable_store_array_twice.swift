// SPDX-License-Identifier: Apache-2.0
// Storing one Cancellable in an array twice appends two different entries.
import Combine
import ProbeKit

func probe_Combine_Sink_cancellable_store_array_twice(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    let counter = Counter()
    var list: [AnyCancellable] = []
    counter.store(in: &list)
    counter.store(in: &list)
    r.record("count", list.count)
    r.record("distinct", list.first != list.last)
}
