// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_basic_negative(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("number", f.number(from: "-98,765.25")?.doubleValue)
}
