// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_NameStyle_init_rawValue(_ r: Recorder) {
    let f: (Int) -> NSTimeZone.NameStyle? = { NSTimeZone.NameStyle(rawValue: $0) }
    _ = f
    r.record("compiled", true)
}
