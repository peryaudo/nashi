// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_copy_keeps_padding_scientific(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .scientific
    f.formatWidth = 12
    f.paddingCharacter = "."
    f.roundingMode = .floor
    let copy = f.copy() as? NumberFormatter
    r.record("width", copy?.formatWidth)
    r.record("string", copy?.string(from: 12345.6789))
}
