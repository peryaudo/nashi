// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_percent_ja_JP_negative(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "ja_JP")
    f.numberStyle = .percent
    r.record("strings", [0.456, -0.456, 12.0].map { f.string(from: NSNumber(value: $0)) })
}
