// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_allowsFloats_false_formats(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.allowsFloats = false
    r.record("string", f.string(from: 1.5))
    r.record("maximumFractionDigits", f.maximumFractionDigits)
}
