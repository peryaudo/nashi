// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_locale_changes_separators_back(_ r: Recorder) {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    f.locale = Locale(identifier: "en_IN")
    let indian = f.string(from: 7654321.5)
    f.locale = Locale(identifier: "es_ES")
    let spanish = f.string(from: 7654321.5)
    r.record("strings", [indian, spanish])
}
