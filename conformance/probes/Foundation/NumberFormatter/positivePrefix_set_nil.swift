// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_positivePrefix_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positivePrefix = "<"
    f.positivePrefix = nil
    r.record("readBack", f.positivePrefix)
    r.record("string", f.string(from: 42.5))
}
