// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_NameStyle(_ r: Recorder) {
    let type: NSTimeZone.NameStyle.Type = NSTimeZone.NameStyle.self
    _ = type
    r.record("compiled", true)
}
