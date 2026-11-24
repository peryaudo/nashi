// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_percent_spaced(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    r.record("spaced", f.number(from: "25 %")?.doubleValue)
    r.record("negative", f.number(from: "-25%")?.doubleValue)
    r.record("fraction", f.number(from: "2.5%")?.doubleValue)
}
