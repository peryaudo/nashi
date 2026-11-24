// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formattingContext_survives_style_change(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.formattingContext = .standalone
    f.numberStyle = .spellOut
    r.record("isStandalone", f.formattingContext == .standalone)
    r.record("string", f.string(from: 42))
}
