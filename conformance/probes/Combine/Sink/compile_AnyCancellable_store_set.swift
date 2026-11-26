// SPDX-License-Identifier: Apache-2.0
// Compile probe: store(in:) takes a set of AnyCancellable by reference.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_AnyCancellable_store_set(_ r: Recorder) {
    let keep: (AnyCancellable, inout Set<AnyCancellable>) -> Void = { $0.store(in: &$1) }
    _ = keep
    r.record("compiles", true)
}
