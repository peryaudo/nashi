// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(output:completion:) takes the elements and the completion.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Record_init_output_completion(_ r: Recorder) {
    struct Failed: Error {}
    let make: ([Int], Subscribers.Completion<Failed>) -> Record<Int, Failed> = Record<Int, Failed>.init(output:completion:)
    _ = make
    r.record("compiles", true)
}
