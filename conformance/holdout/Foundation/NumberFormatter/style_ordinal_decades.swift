// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_ordinal_decades(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .ordinal
    r.record("strings", [0, 10, 23, 42, 112, 1003].map { f.string(from: NSNumber(value: $0)) })
}
