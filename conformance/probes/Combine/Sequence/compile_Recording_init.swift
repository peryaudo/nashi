// SPDX-License-Identifier: Apache-2.0
// Compile probe: init() takes nothing.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Recording_init(_ r: Recorder) {
    struct Failed: Error {}
    let make: () -> Record<Int, Failed>.Recording = Record<Int, Failed>.Recording.init
    _ = make
    r.record("compiles", true)
}
