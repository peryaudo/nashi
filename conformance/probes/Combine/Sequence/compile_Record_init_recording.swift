// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(recording:) takes a recording.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Record_init_recording(_ r: Recorder) {
    struct Failed: Error {}
    let make: (Record<Int, Failed>.Recording) -> Record<Int, Failed> = Record<Int, Failed>.init(recording:)
    _ = make
    r.record("compiles", true)
}
