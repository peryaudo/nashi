// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_maximumUnitCount_two_of_three(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .abbreviated
    f.allowedUnits = [.hour, .minute, .second]
    f.maximumUnitCount = 2
    r.record("s3629", f.string(from: TimeInterval(3629)))
    r.record("s3690", f.string(from: TimeInterval(3690)))
    r.record("s7199", f.string(from: TimeInterval(7199)))
    r.record("s3725", f.string(from: TimeInterval(3725)))
}
