// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_allowsFloats_true_again(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.allowsFloats = false
    f.allowsFloats = true
    r.record("number", f.number(from: "1.5")?.doubleValue)
}
