// SPDX-License-Identifier: Apache-2.0
// U11: the class against the struct.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_names_en_us(_ r: Recorder) {
    let styles: [NSTimeZone.NameStyle] = [NSTimeZone.NameStyle.standard, .shortStandard, .daylightSaving, .shortDaylightSaving, .generic, .shortGeneric]
    for identifier in ["America/New_York", "Europe/London", "Asia/Tokyo", "Asia/Kolkata", "Australia/Lord_Howe"] {
        let zone = NSTimeZone(name: identifier)!
        let value = TimeZone(identifier: identifier)!
        let locale: Locale? = Locale(identifier: "en_US")
        let names = styles.map { zone.localizedName($0, locale: locale) }
        r.record("\(identifier).names", names)
        r.record("\(identifier).sameAsStruct", names == styles.map { value.localizedName(for: $0, locale: locale) })
    }
}
