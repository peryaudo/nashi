// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimum_above_maximum(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minimum = 20
    f.maximum = 10
    r.record("minimum", f.minimum?.doubleValue)
    r.record("maximum", f.maximum?.doubleValue)
    r.record("between", f.number(from: "15")?.doubleValue)
    r.record("below", f.number(from: "5")?.doubleValue)
    r.record("above", f.number(from: "25")?.doubleValue)
}
