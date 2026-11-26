// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a cancellable that is still alive lets go of its closure after cancel().
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_releases_closure_after_cancel(_ r: Recorder) {
    final class Token {}
    weak var weakToken: Token?
    func make() -> AnyCancellable {
        let token = Token()
        weakToken = token
        return AnyCancellable { _ = token }
    }
    let cancellable = make()
    r.record("alive before", weakToken != nil)
    cancellable.cancel()
    r.record("alive after", weakToken != nil)
    withExtendedLifetime(cancellable) {}
}
