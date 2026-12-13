// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_phraseNames_en_US_POSIX_abbreviated(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US_POSIX")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    let units: [(String, NSCalendar.Unit, WritableKeyPath<DateComponents, Int?>)] = [
        ("year", .year, \DateComponents.year),
        ("month", .month, \DateComponents.month),
        ("weekOfMonth", .weekOfMonth, \DateComponents.weekOfMonth),
        ("day", .day, \DateComponents.day),
        ("hour", .hour, \DateComponents.hour),
        ("minute", .minute, \DateComponents.minute),
        ("second", .second, \DateComponents.second),
    ]
    for (name, unit, path) in units {
        f.allowedUnits = unit
        var components = DateComponents()
        components[keyPath: path] = 5
        f.includesApproximationPhrase = true
        f.includesTimeRemainingPhrase = false
        r.record(name + "_approximation", f.string(from: components))
        f.includesApproximationPhrase = false
        f.includesTimeRemainingPhrase = true
        r.record(name + "_remaining", f.string(from: components))
        f.includesApproximationPhrase = true
        r.record(name + "_both", f.string(from: components))
    }
}
