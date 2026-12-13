// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_copy_keeps_properties(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "fr_FR")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.day, .hour, .minute]
    f.zeroFormattingBehavior = .pad
    f.maximumUnitCount = 2
    f.allowsFractionalUnits = true
    f.collapsesLargestUnit = true
    f.includesApproximationPhrase = true
    f.includesTimeRemainingPhrase = true
    f.referenceDate = Date(timeIntervalSinceReferenceDate: 2678400)
    f.formattingContext = .standalone
    let copy = f.copy() as? DateComponentsFormatter
    r.record("distinct", copy !== f)
    r.record("unitsStyle", copy?.unitsStyle.rawValue)
    r.record("allowedUnits", copy?.allowedUnits.rawValue)
    r.record("zeroBehavior", copy?.zeroFormattingBehavior.rawValue)
    r.record("maximumUnitCount", copy?.maximumUnitCount)
    r.record("fractional", copy?.allowsFractionalUnits)
    r.record("collapses", copy?.collapsesLargestUnit)
    r.record("approximation", copy?.includesApproximationPhrase)
    r.record("remaining", copy?.includesTimeRemainingPhrase)
    r.record("referenceDate", copy?.referenceDate?.timeIntervalSinceReferenceDate)
    r.record("context", copy?.formattingContext.rawValue)
    r.record("calendarLocale", copy?.calendar?.locale?.identifier)
}
