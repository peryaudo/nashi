// SPDX-License-Identifier: Apache-2.0
// U12: zero offset names and aliases in the list.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_known_identifiers_membership(_ r: Recorder) {
    let identifiers = Set(TimeZone.knownTimeZoneIdentifiers)
    for name in ["UTC", "GMT", "Asia/Calcutta", "Asia/Kolkata", "Europe/Kiev", "Europe/Kyiv", "US/Eastern"] {
        r.record(name, identifiers.contains(name))
    }
}
