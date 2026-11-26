// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(initialValue:) of Published takes the value.
import Combine
import ProbeKit

func probe_Combine_Published_compile_Published_init_initialValue(_ r: Recorder) {
    let make: (Int) -> Published<Int> = Published<Int>.init(initialValue:)
    let other: (String?) -> Published<String?> = { Published(initialValue: $0) }
    _ = (make, other)

    r.record("compiles", true)
}
