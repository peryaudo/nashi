// SPDX-License-Identifier: Apache-2.0
// Compile probe: the enumeration Publishers is a namespace that names Publishers.Sequence.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_type_Publishers(_ r: Recorder) {
    let namespace: Any.Type = Publishers.self
    let nested: Any.Type = Publishers.Sequence<[Int], Never>.self
    _ = (namespace, nested)
    r.record("compiles", true)
}
