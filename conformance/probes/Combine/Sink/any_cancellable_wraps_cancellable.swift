// SPDX-License-Identifier: Apache-2.0
// A cancellable made of another Cancellable forwards cancel() to it.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_wraps_cancellable(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    let counter = Counter()
    let cancellable = AnyCancellable(counter)
    r.record("before", counter.cancels)
    cancellable.cancel()
    r.record("after", counter.cancels)
}
