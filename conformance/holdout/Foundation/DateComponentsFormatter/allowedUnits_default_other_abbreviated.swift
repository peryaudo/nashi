// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_allowedUnits_default_other_abbreviated(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    r.record("s59", f.string(from: TimeInterval(59)))
    r.record("s700000", f.string(from: TimeInterval(700000)))
    r.record("s3000000", f.string(from: TimeInterval(3000000)))
}
