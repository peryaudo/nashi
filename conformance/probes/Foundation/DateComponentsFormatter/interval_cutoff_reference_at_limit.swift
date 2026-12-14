// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_interval_cutoff_reference_at_limit(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour]
    let limit: TimeInterval = 184_342_309.0 * 86400
    var texts: [String?] = []
    for offset: TimeInterval in [-86400, 0, 86400, 100 * 86400] {
        f.referenceDate = Date(timeIntervalSinceReferenceDate: limit + offset)
        let values: [TimeInterval] = [3600, 2 * 86400, 100 * 86400]
        texts += values.map { f.string(from: $0) }
    }
    r.record("texts", texts)
}
