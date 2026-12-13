// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_init_from(_ r: Recorder) {
    let f: (any Decoder) throws -> TimeZone = { try TimeZone(from: $0) }
    _ = f
    r.record("compiled", true)
}
