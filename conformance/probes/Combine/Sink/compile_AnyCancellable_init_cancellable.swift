// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(_:) takes any Cancellable.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_AnyCancellable_init_cancellable(_ r: Recorder) {
    func make<C: Cancellable>(_ canceller: C) -> AnyCancellable {
        AnyCancellable(canceller)
    }
    let erase: (AnyCancellable) -> AnyCancellable = { make($0) }
    _ = erase
    r.record("compiles", true)
}
