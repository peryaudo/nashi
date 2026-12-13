// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_rounding_other_seconds(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.minute, .second]
    r.record("s125_5", f.string(from: TimeInterval(125.5)))
    r.record("s3599_5", f.string(from: TimeInterval(3599.5)))
    r.record("s0_4", f.string(from: TimeInterval(0.4)))
    r.record("s0_5", f.string(from: TimeInterval(0.5)))
}
