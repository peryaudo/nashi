// SPDX-License-Identifier: Apache-2.0
// Emptying the set cancels a Cancellable that store(in:) put there.
// The public set observes the same behavior with other inputs in cancellable_store_set_release_cancels.
import Combine
import ProbeKit

func probe_Combine_Sink_cancellable_store_set_struct_release_cancels(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    struct Flag: Cancellable {
        let counter: Counter
        func cancel() {
            counter.cancels += 1
        }
    }
    let counter = Counter()
    var set = Set<AnyCancellable>()
    Flag(counter: counter).store(in: &set)
    r.record("while stored", counter.cancels)
    set.removeAll()
    r.record("after removal", counter.cancels)
}
