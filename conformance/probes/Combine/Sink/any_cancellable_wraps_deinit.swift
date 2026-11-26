// SPDX-License-Identifier: Apache-2.0
// Letting go of a cancellable made of another Cancellable cancels that one.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_wraps_deinit(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    let counter = Counter()
    var cancellable: AnyCancellable? = AnyCancellable(counter)
    withExtendedLifetime(cancellable) { r.record("while held", counter.cancels) }
    cancellable = nil
    r.record("after release", counter.cancels)
}
