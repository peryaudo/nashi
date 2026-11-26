// SPDX-License-Identifier: Apache-2.0
// store(in:) of a Cancellable puts one AnyCancellable into the set and does not cancel.
import Combine
import ProbeKit

func probe_Combine_Sink_cancellable_store_set(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    let counter = Counter()
    var set = Set<AnyCancellable>()
    counter.store(in: &set)
    r.record("count", set.count)
    r.record("cancels", counter.cancels)
}
