// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_maximumUnitCount_edges(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .minute, .second]
    f.maximumUnitCount = -1
    r.record("getterNegative", f.maximumUnitCount)
    r.record("negative", f.string(from: TimeInterval(3725)))
    f.maximumUnitCount = 100
    r.record("getterLarge", f.maximumUnitCount)
    r.record("large", f.string(from: TimeInterval(3725)))
    f.maximumUnitCount = 0
    r.record("zero", f.string(from: TimeInterval(3725)))
}
