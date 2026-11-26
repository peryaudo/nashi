// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a second cancel() reaches the wrapped Cancellable again.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_wraps_cancel_twice(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    let counter = Counter()
    let cancellable = AnyCancellable(counter)
    for _ in 0..<2 {
        cancellable.cancel()
    }
    r.record("cancels", counter.cancels)
}
