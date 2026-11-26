// SPDX-License-Identifier: Apache-2.0
// Compile probe: == compares two AnyCancellable.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_AnyCancellable_equal(_ r: Recorder) {
    let equal: (AnyCancellable, AnyCancellable) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
