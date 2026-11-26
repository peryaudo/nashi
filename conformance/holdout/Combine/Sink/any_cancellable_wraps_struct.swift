// SPDX-License-Identifier: Apache-2.0
// A cancellable made of another Cancellable forwards cancel() to it.
// The public set observes the same behavior with other inputs in any_cancellable_wraps_cancellable.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_wraps_struct(_ r: Recorder) {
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
    let cancellable = AnyCancellable(Flag(counter: counter))
    r.record("before", counter.cancels)
    cancellable.cancel()
    r.record("after", counter.cancels)
}
