// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positivePrefix_pattern_characters(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positivePrefix = "#0%"
    r.record("readBack", f.positivePrefix)
    r.record("string", f.string(from: 5))
}
