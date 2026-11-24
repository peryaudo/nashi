// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_coding_round_trip_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .percent
    f.minimumFractionDigits = 2
    f.roundingMode = .up
    let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false)
    r.record("archived", data != nil)
    let unarchiver = data.flatMap { try? NSKeyedUnarchiver(forReadingFrom: $0) }
    unarchiver?.requiresSecureCoding = false
    let decoded = unarchiver?.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NumberFormatter
    r.record("decoded", decoded != nil)
    r.record("isUp", decoded?.roundingMode == .up)
    r.record("string", decoded?.string(from: 0.12341))
}
