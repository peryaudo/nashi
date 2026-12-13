// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_copy_change_is_independent(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .full
    f.allowedUnits = [.hour, .minute]
    let copy = f.copy() as? DateComponentsFormatter
    copy?.unitsStyle = .abbreviated
    r.record("original", f.string(from: TimeInterval(3660)))
    r.record("copy", copy?.string(from: TimeInterval(3660)))
}
