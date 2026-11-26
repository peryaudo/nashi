// SPDX-License-Identifier: Apache-2.0
// Emptying the set cancels a Cancellable that store(in:) put there.
import Combine
import ProbeKit

func probe_Combine_Sink_cancellable_store_set_release_cancels(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    let counter = Counter()
    var set = Set<AnyCancellable>()
    counter.store(in: &set)
    r.record("while stored", counter.cancels)
    set.removeAll()
    r.record("after removal", counter.cancels)
}
