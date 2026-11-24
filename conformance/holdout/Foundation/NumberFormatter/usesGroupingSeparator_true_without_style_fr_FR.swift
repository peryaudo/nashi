// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesGroupingSeparator_true_without_style_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.usesGroupingSeparator = true
    r.record("groupingSize", f.groupingSize)
    r.record("string", f.string(from: 7654321))
}
