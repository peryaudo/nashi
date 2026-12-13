// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_alwaysShows_scientific_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .scientific
    f.alwaysShowsDecimalSeparator = true
    r.record("strings", [5000.0, 12.0].map { f.string(from: NSNumber(value: $0)) })
}
