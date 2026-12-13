// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_coding_round_trip_decimal_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 1
    f.roundingMode = .halfDown
    f.positivePrefix = "+"
    let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false)
    let unarchiver = data.flatMap { try? NSKeyedUnarchiver(forReadingFrom: $0) }
    unarchiver?.requiresSecureCoding = false
    let decoded = unarchiver?.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NumberFormatter
    r.record("decoded", decoded != nil)
    r.record("string", decoded?.string(from: 1234.25))
    r.record("locale", decoded?.locale.identifier)
}
