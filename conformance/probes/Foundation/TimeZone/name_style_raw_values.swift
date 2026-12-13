// SPDX-License-Identifier: Apache-2.0
// U27.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_name_style_raw_values(_ r: Recorder) {
    let styles: [NSTimeZone.NameStyle] = [.standard, .shortStandard, .daylightSaving, .shortDaylightSaving, .generic, .shortGeneric]
    r.record("rawValues", styles.map(\.rawValue))
}
