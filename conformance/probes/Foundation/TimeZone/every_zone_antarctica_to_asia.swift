// SPDX-License-Identifier: Apache-2.0
// U13: offsets and abbreviations of every known identifier (part of the domain).
// Abbreviations depend on the current locale; the oracle runs en_US_POSIX.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_every_zone_antarctica_to_asia(_ r: Recorder) {
    let j = Date(timeIntervalSinceReferenceDate: 758635200)  // 2025-01-15T12:00:00Z
    let s = Date(timeIntervalSinceReferenceDate: 771681600)  // 2025-06-15T12:00:00Z
    for identifier in TimeZone.knownTimeZoneIdentifiers where identifier >= "An" && identifier < "Au" {
        let zone = TimeZone(identifier: identifier)!
        r.record("\(identifier).offsets", [zone.secondsFromGMT(for: j), zone.secondsFromGMT(for: s)])
        r.record("\(identifier).abbreviations", [zone.abbreviation(for: j), zone.abbreviation(for: s)])
    }
    r.record("done", true)
}
