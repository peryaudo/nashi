// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether storing one Cancellable in a set twice gives one entry or two.
// The public set observes the same behavior with other inputs in cancellable_store_set_twice.
import Combine
import ProbeKit

func probe_Combine_Sink_cancellable_store_set_twice_other(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    let counter = Counter()
    var set = Set<AnyCancellable>()
    for _ in 0..<3 {
        counter.store(in: &set)
    }
    r.record("count", set.count)
    set.removeAll()
    r.record("cancels after removal", counter.cancels)
}
