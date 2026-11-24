// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_spellOut(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .spellOut
    r.record("words", f.number(from: "one hundred twenty-three")?.doubleValue)
    r.record("digits", f.number(from: "123")?.doubleValue)
    r.record("capitalized", f.number(from: "Twelve")?.doubleValue)
}
