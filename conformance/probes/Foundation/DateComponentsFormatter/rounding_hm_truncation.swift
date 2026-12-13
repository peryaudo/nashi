// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_rounding_hm_truncation(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .minute]
    r.record("s3599", f.string(from: TimeInterval(3599)))
    r.record("s3629", f.string(from: TimeInterval(3629)))
    r.record("s3630", f.string(from: TimeInterval(3630)))
    r.record("s3661", f.string(from: TimeInterval(3661)))
}
