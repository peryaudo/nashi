// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_default(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    r.record("unconfigured", f.multiplier?.doubleValue)
    f.numberStyle = .decimal
    r.record("decimal", f.multiplier?.doubleValue)
}
