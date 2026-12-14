// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_interval_cutoff_reference_distant_other(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day]
    let limit: TimeInterval = 184_342_309.0 * 86400
    var texts: [String?] = []
    f.referenceDate = Date(timeIntervalSinceReferenceDate: limit - 5.0e11)
    let values: [TimeInterval] = [4.0e11, 5.0e11 - 2 * 86400, 5.0e11 + 2 * 86400, 7.0e11]
    texts += values.map { f.string(from: $0) }
    r.record("texts", texts)
}
