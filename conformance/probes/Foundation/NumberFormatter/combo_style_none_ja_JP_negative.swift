// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_none_ja_JP_negative(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "ja_JP")
    f.numberStyle = .none
    r.record("strings", [-2.5, -3.5, 1234567.8].map { f.string(from: NSNumber(value: $0)) })
}
