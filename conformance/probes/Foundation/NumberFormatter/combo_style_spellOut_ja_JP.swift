// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_spellOut_ja_JP(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "ja_JP")
    f.numberStyle = .spellOut
    r.record("strings", [0, 21, 1234, 0.5].map { f.string(from: NSNumber(value: $0)) })
}
