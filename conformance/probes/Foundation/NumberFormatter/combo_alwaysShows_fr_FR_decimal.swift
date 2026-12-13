// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_alwaysShows_fr_FR_decimal(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .decimal
    f.alwaysShowsDecimalSeparator = true
    f.maximumFractionDigits = 0
    r.record("strings", [5.0, 1234.0, -8.0].map { f.string(from: NSNumber(value: $0)) })
}
