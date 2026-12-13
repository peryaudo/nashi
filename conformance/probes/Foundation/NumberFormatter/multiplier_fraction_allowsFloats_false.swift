// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_fraction_allowsFloats_false(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.allowsFloats = false
    f.multiplier = 1.5
    r.record("zero", f.number(from: "0")?.stringValue)
    r.record("large", f.number(from: "9007199254740993")?.stringValue)
    r.record("six", f.number(from: "6")?.stringValue)
    r.record("seven", f.number(from: "7")?.stringValue)
}
