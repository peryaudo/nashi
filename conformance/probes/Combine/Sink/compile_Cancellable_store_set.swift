// SPDX-License-Identifier: Apache-2.0
// Compile probe: every Cancellable has store(in:) for a set of AnyCancellable.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Cancellable_store_set(_ r: Recorder) {
    func keep<T: Cancellable>(_ value: T, in set: inout Set<AnyCancellable>) {
        value.store(in: &set)
    }
    let existential: (any Cancellable, inout Set<AnyCancellable>) -> Void = { $0.store(in: &$1) }
    _ = existential
    r.record("compiles", true)
}
