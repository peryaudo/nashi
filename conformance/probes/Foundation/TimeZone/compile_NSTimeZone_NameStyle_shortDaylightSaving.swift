// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_NameStyle_shortDaylightSaving(_ r: Recorder) {
    let style: NSTimeZone.NameStyle = .shortDaylightSaving
    _ = style
    r.record("compiled", true)
}
