// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_percent_fraction(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    r.record("fraction", f.number(from: "12.5%")?.doubleValue)
    r.record("negative", f.number(from: "-40%")?.doubleValue)
    r.record("spaced", f.number(from: "40 %")?.doubleValue)
}
