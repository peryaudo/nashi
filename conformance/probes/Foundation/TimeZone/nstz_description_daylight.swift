// SPDX-License-Identifier: Apache-2.0
// U38: the text of a zone in daylight saving time. The two zones' daylight periods
// together cover the year, and only what follows the standard parts is recorded.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_description_daylight(_ r: Recorder) {
    let zones = ["America/New_York", "Australia/Sydney"].map { NSTimeZone(name: $0)! }
    let zone = zones.first { $0.isDaylightSavingTime }
    r.record("found", zone != nil)
    guard let zone else { return }
    let text = zone.description
    let prefix = "\(zone.name) (\(zone.abbreviation ?? "")) offset \(zone.secondsFromGMT)"
    r.record("prefixMatches", text.hasPrefix(prefix))
    if text.hasPrefix(prefix) {
        r.record("suffix", String(text.dropFirst(prefix.count)))
    }
    r.record("debugSame", zone.debugDescription == text)
}
