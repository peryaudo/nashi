// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumIntegerDigits_set_formats_two(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumIntegerDigits = 2
    r.record("readBack", f.maximumIntegerDigits)
    r.record("strings", [2468.5, -13579.0, 7.0].map { f.string(from: NSNumber(value: $0)) })
}
