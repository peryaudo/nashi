// SPDX-License-Identifier: Apache-2.0
// Emptying the array cancels a Cancellable that store(in:) appended.
import Combine
import ProbeKit

func probe_Combine_Sink_cancellable_store_array_release_cancels(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    let counter = Counter()
    var list: [AnyCancellable] = []
    counter.store(in: &list)
    r.record("while stored", counter.cancels)
    list.removeAll()
    r.record("after removal", counter.cancels)
}
