// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_zone_samples(_ r: Recorder) {
    let a = Date(timeIntervalSinceReferenceDate: 758635200)
    let b = Date(timeIntervalSinceReferenceDate: 771681600)
    for identifier in ["Africa/Cairo", "America/Phoenix", "Asia/Gaza", "Australia/Eucla", "Europe/Lisbon", "Pacific/Kiritimati"] {
        let zone = TimeZone(identifier: identifier)!
        r.record("\(identifier).offsets", [zone.secondsFromGMT(for: a), zone.secondsFromGMT(for: b)])
        r.record("\(identifier).abbreviations", [zone.abbreviation(for: a), zone.abbreviation(for: b)])
        let locale = Locale(identifier: "en_US")
        r.record("\(identifier).names", [zone.localizedName(for: .standard, locale: locale), zone.localizedName(for: .generic, locale: locale)])
    }
}
