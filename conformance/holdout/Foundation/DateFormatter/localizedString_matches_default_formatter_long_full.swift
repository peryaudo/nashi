// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_localizedString_matches_default_formatter_long_full(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 730904829)  // 2024-02-29T13:07:09Z
    let f = DateFormatter()
    f.formatterBehavior = .behavior10_4
    f.dateStyle = .long
    f.timeStyle = .full
    let viaFormatter = f.string(from: date)
    let viaClass = DateFormatter.localizedString(from: date, dateStyle: .long, timeStyle: .full)
    r.record("equal", viaFormatter == viaClass)
}
