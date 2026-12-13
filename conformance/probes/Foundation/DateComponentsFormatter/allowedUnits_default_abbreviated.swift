// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_allowedUnits_default_abbreviated(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    r.record("s3725", f.string(from: TimeInterval(3725)))
    r.record("s90061", f.string(from: TimeInterval(90061)))
    r.record("s40000000", f.string(from: TimeInterval(40000000)))
}
