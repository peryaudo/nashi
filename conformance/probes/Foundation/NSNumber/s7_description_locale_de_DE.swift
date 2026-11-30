// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s7_description_locale_de_DE(_ r: Recorder) {
    func scalars(_ s: String) -> [Int] { s.unicodeScalars.map { Int($0.value) } }
    let locale = Locale(identifier: "de_DE")
    let double = NSNumber(value: Double(1234.5)).description(withLocale: locale)
    r.record("double", double)
    r.record("doubleScalars", scalars(double))
    let int = NSNumber(value: Int(1234567)).description(withLocale: locale)
    r.record("int", int)
    r.record("intScalars", scalars(int))
    let negative = NSNumber(value: Double(-0.5)).description(withLocale: locale)
    r.record("negative", negative)
    r.record("negativeScalars", scalars(negative))
    let bool = NSNumber(value: true).description(withLocale: locale)
    r.record("bool", bool)
    r.record("boolScalars", scalars(bool))
}
