// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(record:) takes a closure that receives the recording inout.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Record_init_record(_ r: Recorder) {
    struct Failed: Error {}
    let make: ((inout Record<Int, Failed>.Recording) -> Void) -> Record<Int, Failed> = { Record<Int, Failed>(record: $0) }
    _ = make
    r.record("compiles", true)
}
