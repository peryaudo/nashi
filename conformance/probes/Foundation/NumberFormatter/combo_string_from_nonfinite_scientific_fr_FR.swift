// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_string_from_nonfinite_scientific_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .scientific
    r.record("strings", [Double.nan, Double.infinity, -Double.infinity].map { f.string(from: NSNumber(value: $0)) })
}
