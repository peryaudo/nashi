// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_negativeSuffix_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativeSuffix = ")"
    f.negativeSuffix = nil
    r.record("readBack", f.negativeSuffix)
    r.record("string", f.string(from: -42.5))
}
