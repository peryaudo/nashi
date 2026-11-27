// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property output is an array of the output type and can only be read.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Recording_output(_ r: Recorder) {
    struct Failed: Error {}
    let path: KeyPath<Record<Int, Failed>.Recording, [Int]> = \.output
    _ = path
    r.record("compiles", true)
}
