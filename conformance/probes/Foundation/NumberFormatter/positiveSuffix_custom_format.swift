// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positiveSuffix_custom_format(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveSuffix = ">"
    r.record("readBack", f.positiveSuffix)
    r.record("string", f.string(from: 42.5))
}
