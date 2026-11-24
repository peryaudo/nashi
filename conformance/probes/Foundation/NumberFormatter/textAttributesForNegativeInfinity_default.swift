// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForNegativeInfinity_default(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("isNil", f.textAttributesForNegativeInfinity == nil)
    r.record("count", f.textAttributesForNegativeInfinity?.count)
}
