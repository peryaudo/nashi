// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(sequence:) takes the sequence.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_init(_ r: Recorder) {
    let make: ([Int]) -> Publishers.Sequence<[Int], Never> = Publishers.Sequence<[Int], Never>.init(sequence:)
    _ = make
    r.record("compiles", true)
}
