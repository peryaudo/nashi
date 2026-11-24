// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_set_formats_sixty(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.multiplier = 60
    r.record("readBack", f.multiplier?.doubleValue)
    r.record("string", f.string(from: 2.5))
    r.record("number", f.number(from: "150")?.doubleValue)
}
