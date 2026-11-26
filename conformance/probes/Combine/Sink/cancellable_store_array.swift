// SPDX-License-Identifier: Apache-2.0
// store(in:) of a Cancellable appends one AnyCancellable to a collection.
import Combine
import ProbeKit

func probe_Combine_Sink_cancellable_store_array(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    let counter = Counter()
    let existing = AnyCancellable {}
    var list: [AnyCancellable] = [existing]
    counter.store(in: &list)
    r.record("count", list.count)
    r.record("first is existing", list.first === existing)
    r.record("cancels", counter.cancels)
    list.last?.cancel()
    r.record("cancels after cancel of last", counter.cancels)
}
