// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_coding_round_trip(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.maximumFractionDigits = 3
    let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false)
    r.record("archived", data != nil)
    let unarchiver = data.flatMap { try? NSKeyedUnarchiver(forReadingFrom: $0) }
    unarchiver?.requiresSecureCoding = false
    let decoded = unarchiver?.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NumberFormatter
    r.record("decoded", decoded != nil)
    r.record("maximumFractionDigits", decoded?.maximumFractionDigits)
    r.record("string", decoded?.string(from: 1234.5678))
}
