// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_result_kind_negative(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("integerText", f.number(from: "-1,000")?.stringValue)
    r.record("fractionText", f.number(from: "-0.25")?.stringValue)
}
