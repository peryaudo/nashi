// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_typealias_NameStyle(_ r: Recorder) {
    let style: TimeZone.NameStyle = NSTimeZone.NameStyle.standard
    _ = style
    r.record("compiled", true)
}
