// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_dates_byAdding_value(_ r: Recorder) {
    func need<S: Sendable & Sequence<Date>>(_ sequence: S) -> Bool { true }
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    let start = Date(timeIntervalSinceReferenceDate: 0)
    let range: Range<Date>? = nil
    r.record("sequence", need(cal.dates(byAdding: Calendar.Component.day, value: 1, startingAt: start, in: range, wrappingComponents: false)))
}
