// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_copy_with(_ r: Recorder) {
    let f: (NSTimeZone) -> Any = { $0.copy(with: nil) }
    _ = f
    r.record("compiled", true)
}
