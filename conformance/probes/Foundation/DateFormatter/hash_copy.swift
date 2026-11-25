// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_hash_copy(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateStyle = .long
    f.timeStyle = .short
    let copy = f.copy() as? DateFormatter
    r.record("count", copy.map { Set([f, $0]).count })
    r.record("hashesEqual", copy.map { $0.hashValue == f.hashValue })
}
