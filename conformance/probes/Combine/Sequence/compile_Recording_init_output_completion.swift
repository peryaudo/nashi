// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(output:completion:) takes the elements and a completion, which may be left out.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Recording_init_output_completion(_ r: Recorder) {
    struct Failed: Error {}
    let make: ([Int], Subscribers.Completion<Failed>) -> Record<Int, Failed>.Recording = Record<Int, Failed>.Recording.init(output:completion:)
    let short: ([Int]) -> Record<Int, Failed>.Recording = { Record<Int, Failed>.Recording(output: $0) }
    _ = (make, short)
    r.record("compiles", true)
}
