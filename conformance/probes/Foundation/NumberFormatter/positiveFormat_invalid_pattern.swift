// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positiveFormat_invalid_pattern(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "0.0.0"
    r.record("readBack", f.positiveFormat)
    r.record("string", f.string(from: 1.5))
}
