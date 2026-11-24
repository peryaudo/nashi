// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_other_locale_separators(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .decimal
    r.record("native", f.number(from: "1.234,5")?.doubleValue)
    r.record("english", f.number(from: "1,234.5")?.doubleValue)
}
