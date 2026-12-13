// SPDX-License-Identifier: Apache-2.0
// U10: the root locale and no locale.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_names_root_and_nil_locale(_ r: Recorder) {
    let styles: [TimeZone.NameStyle] = [.standard, .shortStandard, .daylightSaving, .shortDaylightSaving, .generic, .shortGeneric]
    for identifier in ["America/New_York", "Europe/London", "Asia/Tokyo", "Asia/Kolkata", "Australia/Lord_Howe"] {
        let zone = TimeZone(identifier: identifier)!
        r.record("\(identifier).root", styles.map { zone.localizedName(for: $0, locale: Locale(identifier: "")) })
        r.record("\(identifier).none", styles.map { zone.localizedName(for: $0, locale: nil) })
    }
}
