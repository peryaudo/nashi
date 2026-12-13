// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_description_percent_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .percent
    f.formatWidth = 5
    r.record("isEmpty", f.description.isEmpty)
    r.record("same", String(describing: f) == f.description)
}
