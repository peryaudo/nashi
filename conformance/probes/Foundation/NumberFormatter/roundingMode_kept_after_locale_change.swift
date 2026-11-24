// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingMode_kept_after_locale_change(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.roundingMode = .up
    f.locale = Locale(identifier: "fr_FR")
    r.record("isUp", f.roundingMode == .up)
    r.record("string", f.string(from: 1.0001))
}
