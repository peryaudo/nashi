// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_description_forms_configured(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .currency
    r.record("isEmpty", f.description.isEmpty)
    r.record("describingMatches", String(describing: f) == f.description)
}
