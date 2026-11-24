// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_coding_round_trip_symbols(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .decimal
    f.groupingSeparator = "_"
    f.negativePrefix = "("
    f.negativeSuffix = ")"
    let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false)
    r.record("archived", data != nil)
    let unarchiver = data.flatMap { try? NSKeyedUnarchiver(forReadingFrom: $0) }
    unarchiver?.requiresSecureCoding = false
    let decoded = unarchiver?.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NumberFormatter
    r.record("decoded", decoded != nil)
    r.record("identifier", decoded?.locale.identifier)
    r.record("string", decoded?.string(from: -1234567.5))
}
