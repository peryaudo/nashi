// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_ordinal_en_GB_teens(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_GB")
    f.numberStyle = .ordinal
    r.record("strings", [11, 12, 13, 101, 111, -2].map { f.string(from: NSNumber(value: $0)) })
}
