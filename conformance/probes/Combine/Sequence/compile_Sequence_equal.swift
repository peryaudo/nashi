// SPDX-License-Identifier: Apache-2.0
// Compile probe: == compares two sequence publishers of an equatable sequence.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_equal(_ r: Recorder) {
    let equal: (Publishers.Sequence<[Int], Never>, Publishers.Sequence<[Int], Never>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
