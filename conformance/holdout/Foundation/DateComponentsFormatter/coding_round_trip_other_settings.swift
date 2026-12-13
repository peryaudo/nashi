// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_coding_round_trip_other_settings(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "ja_JP")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .brief
    f.allowedUnits = [.year, .second]
    f.zeroFormattingBehavior = [.dropMiddle]
    f.maximumUnitCount = 3
    f.includesTimeRemainingPhrase = true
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
