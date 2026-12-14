// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_interval_cutoff_reference_below_limit(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour]
    let limit: TimeInterval = 184_342_309.0 * 86400
    var texts: [String?] = []
    f.referenceDate = Date(timeIntervalSinceReferenceDate: limit - 10 * 86400)
    let values: [TimeInterval] = [86400, 5 * 86400, 9 * 86400, 10 * 86400 - 3600, 10 * 86400, 10 * 86400 + 3600, 11 * 86400, 20 * 86400, 1000 * 86400]
    texts += values.map { f.string(from: $0) }
    r.record("texts", texts)
}
