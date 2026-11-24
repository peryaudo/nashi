// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_dates_byMatching(_ r: Recorder) {
    func need<S: Sendable & Sequence<Date>>(_ sequence: S) -> Bool { true }
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 0)
    let range: Range<Date>? = nil
    r.record("sequence", need(cal.dates(byMatching: DateComponents(hour: 1), startingAt: start, in: range, matchingPolicy: Calendar.MatchingPolicy.nextTime, repeatedTimePolicy: Calendar.RepeatedTimePolicy.first, direction: Calendar.SearchDirection.forward)))
}
