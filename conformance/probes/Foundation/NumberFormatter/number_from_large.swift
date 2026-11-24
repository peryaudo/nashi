// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_large(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("int64Max", f.number(from: "9223372036854775807")?.stringValue)
    r.record("beyondInt64", f.number(from: "9223372036854775808")?.doubleValue)
    r.record("huge", f.number(from: "1" + String(repeating: "0", count: 400))?.doubleValue)
}
