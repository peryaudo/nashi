// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_ordinal_teens(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .ordinal
    r.record("strings", [1, 2, 3, 4, 11, 12, 13, 21, 22, 101, 111].map { f.string(from: NSNumber(value: $0)) })
}
