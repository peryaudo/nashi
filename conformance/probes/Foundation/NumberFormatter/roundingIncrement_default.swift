// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingIncrement_default(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    r.record("unconfigured", f.roundingIncrement?.doubleValue)
    f.numberStyle = .decimal
    r.record("decimal", f.roundingIncrement?.doubleValue)
    f.numberStyle = .currency
    r.record("currency", f.roundingIncrement?.doubleValue)
}
