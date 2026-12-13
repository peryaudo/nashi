// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_identifier_list(_ r: Recorder) {
    let identifiers = Set(TimeZone.knownTimeZoneIdentifiers)
    for name in ["Asia/Saigon", "Asia/Ho_Chi_Minh", "America/Godthab", "America/Nuuk", "Etc/UTC", "Japan", "Europe/Paris"] {
        r.record(name, identifiers.contains(name))
    }
    r.record("classCount", NSTimeZone.knownTimeZoneNames.count == identifiers.count)
}
