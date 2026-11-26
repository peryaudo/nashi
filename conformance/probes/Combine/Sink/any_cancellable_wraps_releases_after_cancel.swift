// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a cancellable that is still alive lets go of the wrapped Cancellable after cancel().
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_wraps_releases_after_cancel(_ r: Recorder) {
    final class Counter: Cancellable {
        var cancels = 0
        func cancel() {
            cancels += 1
        }
    }
    weak var weakCounter: Counter?
    func make() -> AnyCancellable {
        let counter = Counter()
        weakCounter = counter
        return AnyCancellable(counter)
    }
    let cancellable = make()
    r.record("alive before", weakCounter != nil)
    cancellable.cancel()
    r.record("alive after", weakCounter != nil)
    withExtendedLifetime(cancellable) {}
}
