// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_hash_into(_ r: Recorder) {
    let f: (TimeZone, inout Hasher) -> Void = { $0.hash(into: &$1) }
    _ = f
    r.record("compiled", true)
}
