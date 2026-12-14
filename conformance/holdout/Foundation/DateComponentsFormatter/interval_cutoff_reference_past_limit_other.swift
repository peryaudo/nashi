// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_interval_cutoff_reference_past_limit_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day]
    let limit: TimeInterval = 184_342_309.0 * 86400
    var texts: [String?] = []
    f.referenceDate = Date(timeIntervalSinceReferenceDate: limit + 3 * 86400)
    let values: [TimeInterval] = [7200, 30 * 86400, 1.0e9]
    texts += values.map { f.string(from: $0) }
    r.record("texts", texts)
}
