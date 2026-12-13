// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_localizedName_for_locale(_ r: Recorder) {
    let f: (TimeZone, TimeZone.NameStyle, Locale?) -> String? = { $0.localizedName(for: $1, locale: $2) }
    _ = f
    r.record("compiled", true)
}
