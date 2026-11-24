// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumIntegerDigits_scientific(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .scientific
    f.maximumIntegerDigits = 3
    r.record("strings", [12345.0, 0.00012, 1.0].map { f.string(from: NSNumber(value: $0)) })
}
