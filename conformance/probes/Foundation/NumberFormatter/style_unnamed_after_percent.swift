// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_unnamed_after_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.setValue(99, forKey: "numberStyle")
    r.record("raw", f.numberStyle.rawValue)
    r.record("string", f.string(from: 1234.5))
}
