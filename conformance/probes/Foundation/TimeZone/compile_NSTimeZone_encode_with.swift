// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_encode_with(_ r: Recorder) {
    let f: (NSTimeZone, NSCoder) -> Void = { $0.encode(with: $1) }
    _ = f
    r.record("compiled", true)
}
