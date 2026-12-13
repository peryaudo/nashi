// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_NameStyle_rawValue(_ r: Recorder) {
    let f: (NSTimeZone.NameStyle) -> Int = { $0.rawValue }
    _ = f
    r.record("compiled", true)
}
