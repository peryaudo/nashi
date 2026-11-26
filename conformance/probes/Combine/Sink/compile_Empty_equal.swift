// SPDX-License-Identifier: Apache-2.0
// Compile probe: == compares two Empty publishers whatever their types.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Empty_equal(_ r: Recorder) {
    struct Plain {}
    struct PlainError: Error {}
    let equal: (Empty<Plain, PlainError>, Empty<Plain, PlainError>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
