// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_interval_cutoff_reference_far_below_limit(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour]
    let limit: TimeInterval = 184_342_309.0 * 86400
    var texts: [String?] = []
    f.referenceDate = Date(timeIntervalSinceReferenceDate: limit - 1.0e12)
    let values: [TimeInterval] = [1.0e12 - 86400, 1.0e12 - 3600, 1.0e12, 1.0e12 + 3600, 1.0e12 + 86400, 2.0e12, 1.0e15]
    texts += values.map { f.string(from: $0) }
    r.record("texts", texts)
}
