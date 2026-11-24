// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_localizedString_matches_default_formatter_full_none(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    let f = DateFormatter()
    f.formatterBehavior = .behavior10_4
    f.dateStyle = .full
    f.timeStyle = .none
    let viaFormatter = f.string(from: date)
    let viaClass = DateFormatter.localizedString(from: date, dateStyle: .full, timeStyle: .none)
    r.record("equal", viaFormatter == viaClass)
}
