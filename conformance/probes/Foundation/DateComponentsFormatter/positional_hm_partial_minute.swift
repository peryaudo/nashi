// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_positional_hm_partial_minute(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .positional
    f.allowedUnits = [.hour, .minute]
    r.record("s3725", f.string(from: TimeInterval(3725)))
    r.record("s3599", f.string(from: TimeInterval(3599)))
    r.record("s59", f.string(from: TimeInterval(59)))
}
