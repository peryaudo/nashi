// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_coding_round_trip_settings(_ r: Recorder) {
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
    var decoded: DateComponentsFormatter?
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false),
       let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) {
        unarchiver.requiresSecureCoding = false
        decoded = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? DateComponentsFormatter
    }
    r.record("decoded", decoded != nil)
    r.record("unitsStyle", decoded?.unitsStyle.rawValue)
    r.record("allowedUnits", decoded?.allowedUnits.rawValue)
    r.record("zeroBehavior", decoded?.zeroFormattingBehavior.rawValue)
    r.record("maximumUnitCount", decoded?.maximumUnitCount)
    r.record("fractional", decoded?.allowsFractionalUnits)
    r.record("collapses", decoded?.collapsesLargestUnit)
    r.record("approximation", decoded?.includesApproximationPhrase)
    r.record("remaining", decoded?.includesTimeRemainingPhrase)
    r.record("referenceDate", decoded?.referenceDate?.timeIntervalSinceReferenceDate)
    r.record("context", decoded?.formattingContext.rawValue)
    r.record("calendarLocale", decoded?.calendar?.locale?.identifier)
}
