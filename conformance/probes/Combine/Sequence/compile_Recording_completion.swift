// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property completion is a completion of the failure type and can only be read.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Recording_completion(_ r: Recorder) {
    struct Failed: Error {}
    let path: KeyPath<Record<Int, Failed>.Recording, Subscribers.Completion<Failed>> = \.completion
    _ = path
    r.record("compiles", true)
}
