// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property recording is a Record.Recording.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Record_recording(_ r: Recorder) {
    struct Failed: Error {}
    let read: (Record<Int, Failed>) -> Record<Int, Failed>.Recording = { $0.recording }
    _ = read
    r.record("compiles", true)
}
