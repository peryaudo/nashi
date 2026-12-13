// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_negative_interval_full_rounding(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour, .minute, .second]
    r.record("sneg3725_5", f.string(from: TimeInterval(-3725.5)))
    r.record("sneg0_4", f.string(from: TimeInterval(-0.4)))
}
