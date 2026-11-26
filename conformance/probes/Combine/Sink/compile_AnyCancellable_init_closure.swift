// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(_:) takes an escaping closure.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_AnyCancellable_init_closure(_ r: Recorder) {
    let make: (@escaping () -> Void) -> AnyCancellable = AnyCancellable.init(_:)
    _ = make
    r.record("compiles", true)
}
