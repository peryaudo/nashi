// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_interval_cutoff_reference_shift(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.day, .hour]
    f.referenceDate = Date(timeIntervalSinceReferenceDate: 0x1p62)
    let values: [TimeInterval] = [0x1p62 - 1024, 0x1p62, 0x1p62 + 1024]
    r.record("texts", values.map { f.string(from: $0) })
}
