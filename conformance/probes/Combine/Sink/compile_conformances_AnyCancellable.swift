// SPDX-License-Identifier: Apache-2.0
// Compile probe: AnyCancellable is a Cancellable and is Hashable.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_conformances_AnyCancellable(_ r: Recorder) {
    func need<T: Cancellable & Equatable & Hashable>(_: T.Type) {}
    need(AnyCancellable.self)
    let cancel: (AnyCancellable) -> () -> Void = AnyCancellable.cancel
    let hash: (AnyCancellable, inout Hasher) -> Void = { $0.hash(into: &$1) }
    _ = (cancel, hash)
    r.record("compiles", true)
}
