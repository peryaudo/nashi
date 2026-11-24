// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingMode_survives_locale_change(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.roundingMode = .down
    f.locale = Locale(identifier: "de_DE")
    r.record("isDown", f.roundingMode == .down)
    r.record("string", f.string(from: 2.9999))
}
