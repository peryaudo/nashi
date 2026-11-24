// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_localizedString_matches_default_formatter_none_long(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: -31622401)  // 1999-12-31T23:59:59Z
    let f = DateFormatter()
    f.formatterBehavior = .behavior10_4
    f.dateStyle = .none
    f.timeStyle = .long
    let viaFormatter = f.string(from: date)
    let viaClass = DateFormatter.localizedString(from: date, dateStyle: .none, timeStyle: .long)
    r.record("equal", viaFormatter == viaClass)
}
