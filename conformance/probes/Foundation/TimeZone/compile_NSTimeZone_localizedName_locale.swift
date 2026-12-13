// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_compile_NSTimeZone_localizedName_locale(_ r: Recorder) {
    let f: (NSTimeZone, NSTimeZone.NameStyle, Locale?) -> String? = { $0.localizedName($1, locale: $2) }
    _ = f
    r.record("compiled", true)
}
