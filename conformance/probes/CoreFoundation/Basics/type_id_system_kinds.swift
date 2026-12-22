// SPDX-License-Identifier: Apache-2.0
// U16: identifiers of calendars, locales, time zones, errors and character sets.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_type_id_system_kinds(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("object", NSObject()),
        ("calendar", NSCalendar(calendarIdentifier: .gregorian)!),
        ("locale", NSLocale(localeIdentifier: "en_US_POSIX")),
        ("time_zone", NSTimeZone(forSecondsFromGMT: 0)),
        ("error", NSError(domain: "probe", code: 1, userInfo: nil)),
        ("character_set", NSCharacterSet(charactersIn: "ab")),
        ("mutable_character_set", NSMutableCharacterSet()),
    ]
    // For each name, the first name in the list whose identifier it shares.
    let ids = values.map { CFGetTypeID($0.1 as CFTypeRef) }
    for (index, value) in values.enumerated() {
        r.record(value.0, values[ids.firstIndex(of: ids[index])!].0)
    }
}
