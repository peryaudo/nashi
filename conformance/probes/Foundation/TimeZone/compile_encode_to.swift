// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_encode_to(_ r: Recorder) {
    let f: (TimeZone, any Encoder) throws -> Void = { try $0.encode(to: $1) }
    _ = f
    r.record("compiled", true)
}
