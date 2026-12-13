// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_static_gmt(_ r: Recorder) {
    let zone = TimeZone.gmt
    r.record("equalsSecondsZero", zone == TimeZone(secondsFromGMT: 0)!)
    r.record("equalsNamed", zone == TimeZone(identifier: "UTC")!)
    r.record("next", zone.nextDaylightSavingTimeTransition(after: Date(timeIntervalSinceReferenceDate: 0))?.timeIntervalSinceReferenceDate)
    r.record("offset", zone.secondsFromGMT(for: Date(timeIntervalSinceReferenceDate: -1000000000)))
    r.record("name", zone.localizedName(for: .standard, locale: Locale(identifier: "fr_FR")))
}
