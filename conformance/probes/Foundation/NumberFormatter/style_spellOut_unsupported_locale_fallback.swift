// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_spellOut_unsupported_locale_fallback(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "tlh")
    f.numberStyle = .spellOut
    r.record("string", f.string(from: 21))
}
