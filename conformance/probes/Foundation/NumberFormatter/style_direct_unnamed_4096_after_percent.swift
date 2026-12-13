// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_direct_unnamed_4096_after_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    guard let s = NumberFormatter.Style(rawValue: 4096) else {
        r.record("constructed", false)
        return
    }
    f.numberStyle = s
    r.record("constructed", true)
    r.record("raw", f.numberStyle.rawValue)
    r.record("text", f.string(from: NSNumber(value: 1234.5)))
}
