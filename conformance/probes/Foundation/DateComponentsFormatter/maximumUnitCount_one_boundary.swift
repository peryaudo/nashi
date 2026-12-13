// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_maximumUnitCount_one_boundary(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .minute]
    f.maximumUnitCount = 1
    r.record("s3599", f.string(from: TimeInterval(3599)))
    r.record("s5399", f.string(from: TimeInterval(5399)))
    r.record("s5400", f.string(from: TimeInterval(5400)))
    r.record("s5401", f.string(from: TimeInterval(5401)))
}
