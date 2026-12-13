// SPDX-License-Identifier: Apache-2.0
// U12: the class list against the struct list.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_known_names_match(_ r: Recorder) {
    let names = NSTimeZone.knownTimeZoneNames
    r.record("count", names.count)
    r.record("sameAsStruct", names == TimeZone.knownTimeZoneIdentifiers)
}
