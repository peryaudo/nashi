// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximum_equal_to_bound(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximum = 10
    r.record("equal", f.number(from: "10")?.doubleValue)
    r.record("equalWithFraction", f.number(from: "10.0")?.doubleValue)
}
