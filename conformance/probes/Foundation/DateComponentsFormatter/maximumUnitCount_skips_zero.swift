// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_maximumUnitCount_skips_zero(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .minute, .second]
    f.maximumUnitCount = 2
    r.record("s3605", f.string(from: TimeInterval(3605)))
    r.record("s3601", f.string(from: TimeInterval(3601)))
}
