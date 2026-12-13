// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_coding_round_trip_padding_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.formatWidth = 12
    f.paddingCharacter = "*"
    f.paddingPosition = .afterPrefix
    let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false)
    let unarchiver = data.flatMap { try? NSKeyedUnarchiver(forReadingFrom: $0) }
    unarchiver?.requiresSecureCoding = false
    let decoded = unarchiver?.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NumberFormatter
    r.record("string", decoded?.string(from: 42.5))
}
