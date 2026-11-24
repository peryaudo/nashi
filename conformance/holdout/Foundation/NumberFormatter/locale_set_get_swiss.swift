// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_locale_set_get_swiss(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_CH")
    f.numberStyle = .decimal
    r.record("identifier", f.locale.identifier)
    r.record("string", f.string(from: 1234567.891))
}
