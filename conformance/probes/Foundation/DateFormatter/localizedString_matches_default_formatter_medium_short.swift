// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_localizedString_matches_default_formatter_medium_short(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 97445)  // 2001-01-02T03:04:05Z
    let f = DateFormatter()
    f.formatterBehavior = .behavior10_4
    f.dateStyle = .medium
    f.timeStyle = .short
    let viaFormatter = f.string(from: date)
    let viaClass = DateFormatter.localizedString(from: date, dateStyle: .medium, timeStyle: .short)
    r.record("equal", viaFormatter == viaClass)
}
