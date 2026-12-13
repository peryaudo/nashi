// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_hash_after_mutation_style_width(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    let set: Set<NumberFormatter> = [f]
    f.numberStyle = .percent
    f.formatWidth = 9
    f.roundingMode = .up
    r.record("stillContained", set.contains(f))
}
