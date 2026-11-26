// SPDX-License-Identifier: Apache-2.0
// store(in:) works on a Cancellable existential.
import Combine
import ProbeKit

func probe_Combine_Sink_cancellable_store_existential(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    let counter = Counter()
    let existential: any Cancellable = counter
    var set = Set<AnyCancellable>()
    existential.store(in: &set)
    r.record("count", set.count)
    set.removeAll()
    r.record("cancels", counter.cancels)
}
