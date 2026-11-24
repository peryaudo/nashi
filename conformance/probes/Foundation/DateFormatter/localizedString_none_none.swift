// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_localizedString_none_none(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 97445)  // 2001-01-02T03:04:05Z
    let text = DateFormatter.localizedString(from: date, dateStyle: .none, timeStyle: .none)
    r.record("isEmpty", text.isEmpty)
}
