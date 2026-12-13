// SPDX-License-Identifier: Apache-2.0
// U12: the list in the order given.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_known_identifiers_whole(_ r: Recorder) {
    let identifiers = TimeZone.knownTimeZoneIdentifiers
    r.record("count", identifiers.count)
    r.record("identifiers", identifiers)
}
