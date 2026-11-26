// SPDX-License-Identifier: Apache-2.0
// cancel() on the entry that store(in:) made cancels the stored Cancellable.
import Combine
import ProbeKit

func probe_Combine_Sink_cancellable_store_set_cancel_forwards(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    let counter = Counter()
    var set = Set<AnyCancellable>()
    counter.store(in: &set)
    set.first?.cancel()
    r.record("cancels", counter.cancels)
}
