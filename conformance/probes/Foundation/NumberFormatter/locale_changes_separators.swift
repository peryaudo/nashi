// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_locale_changes_separators(_ r: Recorder) {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    f.locale = Locale(identifier: "de_DE")
    let german = f.string(from: 1234567.891)
    f.locale = Locale(identifier: "en_US")
    let english = f.string(from: 1234567.891)
    r.record("strings", [german, english])
}
