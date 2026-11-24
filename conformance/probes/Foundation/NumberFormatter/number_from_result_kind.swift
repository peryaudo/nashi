// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_result_kind(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("integerText", f.number(from: "42")?.stringValue)
    r.record("fractionText", f.number(from: "42.5")?.stringValue)
    r.record("zeroFractionText", f.number(from: "42.0")?.stringValue)
    r.record("isDecimalNumber", f.number(from: "42") is NSDecimalNumber)
}
