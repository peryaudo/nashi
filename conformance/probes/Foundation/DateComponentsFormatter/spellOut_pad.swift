// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_spellOut_pad(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .spellOut
    f.allowedUnits = [.hour, .minute, .second]
    f.zeroFormattingBehavior = .pad
    r.record("s3725", f.string(from: TimeInterval(3725)))
}
